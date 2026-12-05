import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:three_bhai/core/error/failures.dart';
import 'package:three_bhai/core/navigation/auth_redirect.dart';
import 'package:three_bhai/core/navigation/password_recovery_intent.dart';
import 'package:three_bhai/features/auth/domain/entities/auth_user.dart';
import 'package:three_bhai/features/auth/domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  AuthUser? get currentUser {
    final user = _client.auth.currentUser;
    return user == null ? null : _map(user);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth
          .signInWithPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 20));
      final user = res.user;
      if (user == null) throw const AuthenticationFailure();
      return _map(user);
    } on Failure {
      rethrow;
    } on AuthException catch (e) {
      throw _fromAuth(e);
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  @override
  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Web confirmation returns to the current deployment. Native builds
      // must override Supabase's Site URL with a registered app deep link so
      // the SDK can exchange the PKCE code on this device.
      final currentUri = Uri.base;
      final emailRedirectTo = currentUri.scheme == 'http' ||
              currentUri.scheme == 'https'
          ? currentUri.origin
          : AuthRedirect.nativeEmailConfirmationRedirect;
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name},
        emailRedirectTo: emailRedirectTo,
      ).timeout(const Duration(seconds: 20));
      final user = res.user;
      if (user == null) throw const Failure('Could not create the account.');
      if (res.session == null) {
        // Email confirmation is switched on in the Supabase project.
        throw const Failure(
          'Account created. Confirm your email, then log in.',
        );
      }
      return _map(user);
    } on Failure {
      rethrow;
    } on AuthException catch (e) {
      throw _fromAuth(e);
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> deleteAccount() async {
    try {
      await _client.functions
          .invoke('delete-account')
          .timeout(const Duration(seconds: 30));
      try {
        await _client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        // The server deletion succeeded; local sign-out is best-effort.
      }
      try {
        await PasswordRecoveryIntent.clearPending();
      } catch (_) {
        // Do not report a deleted account as failed due to local cleanup.
      }
    } on FunctionException catch (e) {
      if (e.status == 401) {
        throw const AuthenticationFailure(
          'Your session expired. Log in again before deleting your account.',
        );
      }
      throw const ServerFailure(
        'Could not delete your account. Please try again later.',
      );
    } on TimeoutException {
      throw const NetworkFailure('Account deletion timed out. Try again.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    await PasswordRecoveryIntent.markPending();
    try {
      await _client.auth
          .resetPasswordForEmail(
            email.trim(),
            redirectTo: _passwordResetRedirect,
          )
          .timeout(const Duration(seconds: 20));
    } on AuthException catch (e) {
      await PasswordRecoveryIntent.clearPending();
      throw _fromAuth(e);
    } on TimeoutException {
      await PasswordRecoveryIntent.clearPending();
      throw const NetworkFailure();
    } catch (_) {
      await PasswordRecoveryIntent.clearPending();
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> updatePassword({required String password}) async {
    try {
      await _client.auth
          .updateUser(UserAttributes(password: password))
          .timeout(const Duration(seconds: 20));
      await PasswordRecoveryIntent.clearPending();
    } on AuthException catch (e) {
      throw _fromAuth(e);
    } on TimeoutException {
      throw const NetworkFailure();
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  String get _passwordResetRedirect {
    if (!kIsWeb) return AuthRedirect.nativePasswordResetRedirect;
    return Uri.base
        .replace(path: '/reset-password', query: null, fragment: null)
        .toString();
  }

  AuthUser _map(User user) => AuthUser(
        id: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['name'] as String?,
      );

  Failure _fromAuth(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return const AuthenticationFailure();
    if (m.contains('already registered')) {
      return const Failure('An account with this email already exists.');
    }
    if (m.contains('email not confirmed')) {
      return const Failure('Confirm your email first, then log in.');
    }
    return Failure(e.message);
  }
}
