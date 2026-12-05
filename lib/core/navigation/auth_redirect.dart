abstract final class AuthRedirect {
  static const passwordResetPath = '/reset-password';
  static const emailConfirmationPath = '/confirm-email';
  static const nativeEmailConfirmationRedirect =
      'com.threebhai.app://auth/confirm-email';
  static const nativePasswordResetRedirect =
      'com.threebhai.app://auth/reset-password';

  /// Identifies the native Supabase sign-up callback. The callback may also
  /// contain a PKCE `code`; the SDK consumes it and emits `signedIn` after
  /// exchanging the code for the newly confirmed session.
  static bool isEmailConfirmation(Uri uri) {
    if (uri.scheme == 'com.threebhai.app' &&
        uri.host == 'auth' &&
        uri.path == emailConfirmationPath) {
      return true;
    }

    if (uri.queryParameters['type'] == 'signup') return true;
    final fragment = uri.fragment;
    if (fragment.isEmpty) return false;

    try {
      if (Uri.splitQueryString(fragment)['type'] == 'signup') return true;
    } on FormatException {
      // Route-style hashes are handled below; unrelated fragments are ignored.
    }

    final fragmentUri = Uri.tryParse(fragment);
    return fragmentUri?.queryParameters['type'] == 'signup';
  }

  /// Identifies a Supabase recovery callback before Supabase initialization can
  /// consume or clean recovery tokens from the incoming URL.
  static bool isPasswordRecovery(Uri uri) {
    if (uri.path == passwordResetPath ||
        uri.queryParameters['type'] == 'recovery') {
      return true;
    }

    final fragment = uri.fragment;
    if (fragment.isEmpty) return false;

    try {
      if (Uri.splitQueryString(fragment)['type'] == 'recovery') return true;
    } on FormatException {
      // A route-style hash is handled below; unrelated fragments are ignored.
    }

    final fragmentUri = Uri.tryParse(fragment);
    return fragmentUri?.path == passwordResetPath ||
        fragmentUri?.queryParameters['type'] == 'recovery';
  }
}
