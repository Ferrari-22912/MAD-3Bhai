import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/core/navigation/auth_redirect.dart';

/// Keeps a short-lived, non-sensitive hint so a PKCE callback that falls back
/// to the app's root URL can still be recognized as a password recovery.
class PasswordRecoveryIntent {
  static const _pendingUntilKey = 'auth_password_recovery_pending_until_v1';
  static const _lifetime = Duration(hours: 1);

  static Future<void> markPending() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt(
        _pendingUntilKey,
        DateTime.now().add(_lifetime).millisecondsSinceEpoch,
      );
    } catch (_) {
      // This hint is best-effort; the explicit reset callback route still works.
    }
  }

  static Future<void> clearPending() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_pendingUntilKey);
    } catch (_) {
      // Storage cleanup must not block password reset.
    }
  }

  /// Returns true for a marked recovery route, recovery token, or PKCE code.
  /// A bare `code` is only treated as recovery while the local reset request is
  /// recent, so ordinary sign-up confirmation callbacks remain unchanged.
  static Future<bool> consumeCallback(Uri uri) async {
    final isExplicitRecovery = AuthRedirect.isPasswordRecovery(uri);
    final hasAuthCode = uri.queryParameters.containsKey('code') ||
        uri.fragment.contains('access_token=') ||
        uri.fragment.contains('code=');

    final SharedPreferences preferences;
    try {
      preferences = await SharedPreferences.getInstance();
    } catch (_) {
      return isExplicitRecovery;
    }
    final pendingUntil = preferences.getInt(_pendingUntilKey);
    final isPending = pendingUntil != null &&
        pendingUntil >= DateTime.now().millisecondsSinceEpoch;

    if (pendingUntil != null && (!isPending || isExplicitRecovery || hasAuthCode)) {
      try {
        await preferences.remove(_pendingUntilKey);
      } catch (_) {
        // Do not keep the UI from opening the recovery screen.
      }
    }

    return isExplicitRecovery || (isPending && hasAuthCode);
  }
}
