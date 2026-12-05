import 'package:flutter_test/flutter_test.dart';
import 'package:three_bhai/core/error/edge_function_error_message.dart';

void main() {
  test('extracts the error message from decoded Edge Function JSON', () {
    expect(
      edgeFunctionErrorMessage({
        'error': 'AI is busy right now. Please wait a few seconds and try again.',
        'code': 'AI_RATE_LIMIT',
      }),
      'AI is busy right now. Please wait a few seconds and try again.',
    );
  });

  test('extracts the error message from an encoded JSON body', () {
    expect(
      edgeFunctionErrorMessage('{"error":"Too many requests"}'),
      'Too many requests',
    );
  });

  test('ignores empty or unrecognized response bodies', () {
    expect(edgeFunctionErrorMessage(null), isNull);
    expect(edgeFunctionErrorMessage('not json'), isNull);
    expect(edgeFunctionErrorMessage({'error': '  '}), isNull);
  });
}
