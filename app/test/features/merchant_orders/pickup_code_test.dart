import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/merchant_orders/scanner/pickup_code.dart';

void main() {
  group('parsePickupPayload', () {
    test('returns the token after the prefix', () {
      expect(parsePickupPayload('studyfuel:pickup:abc123'), 'abc123');
      expect(parsePickupPayload('  studyfuel:pickup:abc123\n'), 'abc123');
    });

    test('rejects anything else', () {
      for (final raw in [
        '',
        'https://example.com',
        'StudyFuel:pickup:abc',
        'studyfuel:pickup:',
        'studyfuel:pickup:   ',
        'xstudyfuel:pickup:abc',
        'SF-7K3Q9P',
      ]) {
        expect(parsePickupPayload(raw), isNull, reason: raw);
      }
    });
  });

  group('normalizeTypedCode', () {
    test('accepts six characters, with or without SF-, any case', () {
      expect(normalizeTypedCode('7K3Q9P'), '7K3Q9P');
      expect(normalizeTypedCode('  7k3q9p '), '7K3Q9P');
      expect(normalizeTypedCode('SF-7K3Q9P'), '7K3Q9P');
      expect(normalizeTypedCode('sf-7k3q9p'), '7K3Q9P');
    });

    test('rejects wrong length and characters', () {
      for (final raw in [
        '',
        'SF-',
        '7K3Q9',
        '7K3Q9PX',
        '7K3Q 9P',
        '7K3Q-9',
        'SF-SF-7K3Q9P',
        'SF7K3Q9P',
      ]) {
        expect(normalizeTypedCode(raw), isNull, reason: raw);
      }
    });
  });
}
