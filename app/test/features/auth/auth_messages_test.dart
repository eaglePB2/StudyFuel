import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';

void main() {
  String m(ApiException e) => AuthMessages.messageFor(e);

  test('every contract code has its own copy, not the server message', () {
    final seen = <String>{};
    final cases = <ApiException>[
      const ApiUnauthorizedException('server', 'unauthenticated'),
      const ApiForbiddenException('server', 'account_deactivated'),
      const ApiForbiddenException('server', 'email_unverified'),
      const ApiValidationException('server', code: 'invalid_credentials'),
      const ApiValidationException('server', code: 'invalid_code'),
      const ApiValidationException('server', code: 'code_expired'),
      const ApiValidationException('server', code: 'too_many_attempts'),
      const ApiThrottledException('server', 30),
    ];
    for (final e in cases) {
      final text = m(e);
      expect(text, isNot('server'), reason: e.code);
      expect(text, isNotEmpty);
      seen.add(text);
    }
    expect(seen.length, cases.length, reason: 'copy should be distinct');
  });

  test('throttled mentions retry_after seconds', () {
    expect(m(const ApiThrottledException('s', 42)), contains('42 seconds'));
    expect(m(const ApiThrottledException('s', 1)), contains('1 second '));
    expect(m(const ApiThrottledException('s')), isNot(contains('null')));
  });

  test('transport errors', () {
    expect(m(const ApiNetworkException()), contains('Could not reach'));
    expect(m(const ApiNetworkException(isTimeout: true)), contains('too long'));
    expect(m(const ApiServerException(500)), contains('our side'));
    expect(m(const ApiUnauthorizedException()), contains('sign in'));
  });

  test('unknown code falls back to the server message', () {
    expect(
      m(const ApiForbiddenException('Custom text', 'weird')),
      'Custom text',
    );
    expect(m(const ApiValidationException('Custom', code: 'weird')), 'Custom');
  });

  test('no code: unknown exception shows its message', () {
    expect(m(const ApiUnknownException('Hmm')), 'Hmm');
  });

  test('top-level messageFor delegates', () {
    expect(
      messageFor(const ApiNetworkException()),
      m(const ApiNetworkException()),
    );
  });
}
