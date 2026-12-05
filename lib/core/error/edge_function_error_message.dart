import 'dart:convert';

/// Extracts a safe user-facing message from the JSON body returned by an
/// Edge Function. Supabase versions may expose that body as either a decoded
/// map or its original JSON string.
String? edgeFunctionErrorMessage(Object? details) {
  Object? decoded = details;
  if (decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } on FormatException {
      return null;
    }
  }

  if (decoded is! Map) return null;
  for (final key in ['error', 'message']) {
    final value = decoded[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}
