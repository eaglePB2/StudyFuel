import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';

void main() {
  String m(ApiException e) => BrowseMessages.messageFor(e);

  test('network and timeout', () {
    expect(m(const ApiNetworkException()), contains('Could not reach'));
    expect(m(const ApiNetworkException(isTimeout: true)), contains('too long'));
  });

  test('throttled, server, unauthorized', () {
    expect(m(const ApiThrottledException()), contains('Too many requests'));
    expect(m(const ApiServerException(500)), contains('on our side'));
    expect(m(const ApiUnauthorizedException()), contains('session'));
  });

  test('email_unverified and not_found by code', () {
    expect(
      m(const ApiForbiddenException('x', 'email_unverified')),
      contains('verify your email'),
    );
    expect(m(const ApiUnknownException('x', 'not_found')), contains('find'));
  });

  test('unknown falls back to generic copy, never server text', () {
    expect(
      m(const ApiUnknownException('raw server text')),
      'Something went wrong. Please try again.',
    );
  });

  test('isNotFound', () {
    expect(isNotFound(const ApiUnknownException('x', 'not_found')), isTrue);
    expect(isNotFound(const ApiUnknownException('x')), isFalse);
    expect(isNotFound(const ApiNetworkException()), isFalse);
    expect(isNotFound(StateError('x')), isFalse);
  });
}
