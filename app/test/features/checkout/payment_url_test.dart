import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/checkout/providers/payment_url.dart';

const _target = 'http://10.0.2.2:8000/payments/return?order=501';

void main() {
  group('urlMatches', () {
    test('the same URL matches, extra PayPal params are allowed', () {
      expect(urlMatches(_target, _target), isTrue);
      expect(urlMatches('$_target&token=T1&PayerID=P1', _target), isTrue);
      expect(
        urlMatches(
          'http://10.0.2.2:8000/payments/return?token=T&order=501',
          _target,
        ),
        isTrue,
      );
    });

    test('scheme and host are case-insensitive', () {
      expect(
        urlMatches('HTTP://10.0.2.2:8000/payments/return?order=501', _target),
        isTrue,
      );
      expect(
        urlMatches(
          'http://Example.com/p?order=1',
          'http://example.COM/p?order=1',
        ),
        isTrue,
      );
    });

    for (final url in [
      'http://10.0.2.2:8000.evil.com/payments/return?order=501',
      'http://10.0.2.2:8001/payments/return?order=501',
      'http://10.0.2.2/payments/return?order=501',
      'https://10.0.2.2:8000/payments/return?order=501',
      'http://evil.com/?u=http://10.0.2.2:8000/payments/return?order=501',
      'http://10.0.2.2:8000/payments/return-evil?order=501',
      'http://10.0.2.2:8000/payments/return/x?order=501',
      'http://10.0.2.2:8000/payments/return/?order=501',
      'http://10.0.2.2:8000/payments/return',
      'http://10.0.2.2:8000/payments/return?order=502',
      'http://10.0.2.2:8000/payments/return?order=5011',
      'http://10.0.2.2:8000/payments/return?order=%',
      '',
      'not a url',
    ]) {
      test(
        'does not match: "$url"',
        () => expect(urlMatches(url, _target), isFalse),
      );
    }

    test('an empty or unparseable target never matches', () {
      expect(urlMatches('', ''), isFalse);
      expect(urlMatches(_target, ''), isFalse);
      expect(urlMatches('/payments/return', '/payments/return'), isFalse);
      expect(urlMatches(_target, 'http://[bad'), isFalse);
    });
  });
}
