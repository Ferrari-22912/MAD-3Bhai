abstract final class AuthRedirect {
  static const passwordResetPath = '/reset-password';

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
