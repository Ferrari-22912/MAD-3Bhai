import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/core/navigation/auth_redirect.dart';
import 'package:three_bhai/core/navigation/password_recovery_intent.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('recognizes the dedicated password reset route', () {
    expect(
      AuthRedirect.isPasswordRecovery(
        Uri.parse('https://recipe.example/reset-password?code=one-time-code'),
      ),
      isTrue,
    );
    expect(
      AuthRedirect.isPasswordRecovery(
        Uri.parse(AuthRedirect.nativePasswordResetRedirect),
      ),
      isTrue,
    );
  });

  test('recognizes native Supabase email confirmation callbacks', () {
    expect(
      AuthRedirect.isEmailConfirmation(
        Uri.parse(
          '${AuthRedirect.nativeEmailConfirmationRedirect}?code=signup-code',
        ),
      ),
      isTrue,
    );
    expect(
      AuthRedirect.isEmailConfirmation(
        Uri.parse('https://recipe.example/?type=signup&code=signup-code'),
      ),
      isTrue,
    );
    expect(
      AuthRedirect.isEmailConfirmation(
        Uri.parse(AuthRedirect.nativePasswordResetRedirect),
      ),
      isFalse,
    );
  });

  test('recognizes recovery markers in a query or token fragment', () {
    expect(
      AuthRedirect.isPasswordRecovery(
        Uri.parse('https://recipe.example/?type=recovery'),
      ),
      isTrue,
    );
    expect(
      AuthRedirect.isPasswordRecovery(
        Uri.parse(
          'https://recipe.example/#access_token=redacted&type=recovery',
        ),
      ),
      isTrue,
    );
  });

  test('does not treat ordinary login or signup callbacks as recovery', () {
    expect(
      AuthRedirect.isPasswordRecovery(
        Uri.parse('https://recipe.example/?code=signup-code&type=signup'),
      ),
      isFalse,
    );
    expect(
      AuthRedirect.isPasswordRecovery(Uri.parse('https://recipe.example/')),
      isFalse,
    );
  });

  test('uses a recent reset request to identify a root PKCE callback', () async {
    await PasswordRecoveryIntent.markPending();
    final callback = Uri.parse('https://recipe.example/?code=one-time-code');

    expect(await PasswordRecoveryIntent.consumeCallback(callback), isTrue);
    expect(await PasswordRecoveryIntent.consumeCallback(callback), isFalse);
  });

  test('does not classify an unmarked signup code as password recovery', () async {
    expect(
      await PasswordRecoveryIntent.consumeCallback(
        Uri.parse('https://recipe.example/?code=signup-code'),
      ),
      isFalse,
    );
  });
}
