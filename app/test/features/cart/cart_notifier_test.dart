import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/features/cart/cart_count_provider.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';

import '../../support/cart_support.dart';
import '../../support/checkout_fixtures.dart';

Future<(ProviderContainer, SharedPreferences)> _make([
  Map<String, Object> stored = const {},
]) async {
  final prefs = await testPrefs(stored);
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return (c, prefs);
}

void _add(ProviderContainer c, CartLine line, {int merchant = 3}) => c
    .read(cartProvider.notifier)
    .add(
      merchantId: merchant,
      merchantName: merchant == 3 ? 'Kopi Corner (demo)' : 'Mamak Express',
      line: line,
    );

void main() {
  test('starts empty', () async {
    final (c, _) = await _make();
    expect(c.read(cartProvider).isEmpty, isTrue);
    expect(c.read(cartCountProvider), 0);
  });

  test('add puts a line in and merges quantity for the same food', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak(qty: 2));
    _add(c, nasiLemak(qty: 3));
    final cart = c.read(cartProvider);
    expect(cart.lines, hasLength(1));
    expect(cart.lines.single.qty, 5);
    expect(cart.merchantId, 3);
    expect(cart.merchantName, 'Kopi Corner (demo)');
  });

  test('quantity is capped at 20 when adding and when setting', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak(qty: 15));
    _add(c, nasiLemak(qty: 15));
    expect(c.read(cartProvider).lines.single.qty, 20);
    c.read(cartProvider.notifier).setQty(41, 99);
    expect(c.read(cartProvider).lines.single.qty, 20);
  });

  test('count is the total quantity over all lines', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak(qty: 2));
    _add(c, tehTarik(qty: 3));
    expect(c.read(cartCountProvider), 5);
    expect(c.read(cartProvider).subtotalSen, 2 * 850 + 3 * 250);
  });

  test('another stall: isOtherStall, and add replaces the cart', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak());
    expect(c.read(cartProvider).isOtherStall(4), isTrue);
    expect(c.read(cartProvider).isOtherStall(3), isFalse);
    _add(c, tehTarik(), merchant: 4);
    final cart = c.read(cartProvider);
    expect(cart.merchantId, 4);
    expect(cart.lines.map((l) => l.foodId), [44]);
  });

  test('replaceWithStall keeps only the new line', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak());
    c
        .read(cartProvider.notifier)
        .replaceWithStall(
          merchantId: 4,
          merchantName: 'Mamak Express',
          line: tehTarik(),
        );
    expect(c.read(cartProvider).lines.map((l) => l.foodId), [44]);
  });

  test(
    'setQty to 0 removes; removing the last line empties the cart',
    () async {
      final (c, _) = await _make();
      _add(c, nasiLemak());
      _add(c, tehTarik());
      c.read(cartProvider.notifier).setQty(44, 0);
      expect(c.read(cartProvider).lines.map((l) => l.foodId), [41]);
      c.read(cartProvider.notifier).remove(41);
      final cart = c.read(cartProvider);
      expect(cart.isEmpty, isTrue);
      expect(cart.merchantId, isNull);
    },
  );

  test('restore puts a removed line back where it was', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak());
    _add(c, tehTarik());
    final notifier = c.read(cartProvider.notifier)..remove(41);
    notifier.restore(
      merchantId: 3,
      merchantName: 'Kopi Corner (demo)',
      line: nasiLemak(),
      index: 0,
    );
    expect(c.read(cartProvider).lines.map((l) => l.foodId), [41, 44]);
  });

  test('restore of the only line brings the stall back', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak());
    final notifier = c.read(cartProvider.notifier)..remove(41);
    expect(c.read(cartProvider).merchantId, isNull);
    notifier.restore(
      merchantId: 3,
      merchantName: 'Kopi Corner (demo)',
      line: nasiLemak(),
      index: 0,
    );
    expect(c.read(cartProvider).merchantId, 3);
    expect(c.read(cartProvider).lines, hasLength(1));
  });

  test('restore is ignored when another stall owns the cart now', () async {
    final (c, _) = await _make();
    _add(c, tehTarik(), merchant: 4);
    c
        .read(cartProvider.notifier)
        .restore(
          merchantId: 3,
          merchantName: 'Kopi Corner (demo)',
          line: nasiLemak(),
          index: 0,
        );
    expect(c.read(cartProvider).lines.map((l) => l.foodId), [44]);
  });

  test('updateCachedPrice changes only the price', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak(qty: 2));
    c.read(cartProvider.notifier).updateCachedPrice(41, 900);
    final line = c.read(cartProvider).lines.single;
    expect(line.cachedPriceSen, 900);
    expect(line.qty, 2);
  });

  test('clear empties the cart', () async {
    final (c, _) = await _make();
    _add(c, nasiLemak());
    c.read(cartProvider.notifier).clear();
    expect(c.read(cartProvider).isEmpty, isTrue);
  });

  group('persistence', () {
    test('round trip: a new container reads what the old one saved', () async {
      final (c, prefs) = await _make();
      _add(c, nasiLemak(qty: 2));
      _add(c, tehTarik());
      final c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c2.dispose);
      final cart = c2.read(cartProvider);
      expect(cart.merchantId, 3);
      expect(cart.merchantName, 'Kopi Corner (demo)');
      expect(
        cart.lines.map((l) => (l.foodId, l.name, l.cachedPriceSen, l.qty)),
        [(41, 'Nasi Lemak Ayam', 850, 2), (44, 'Teh Tarik', 250, 1)],
      );
    });

    test('an emptied cart is removed from storage', () async {
      final (c, prefs) = await _make();
      _add(c, nasiLemak());
      expect(prefs.getString(CartNotifier.storageKey), isNotNull);
      c.read(cartProvider.notifier).clear();
      expect(prefs.getString(CartNotifier.storageKey), isNull);
    });

    for (final bad in [
      'not json {',
      '[]',
      '{"merchant_id": 3}',
      '{"merchant_id": 3, "merchant_name": "x", "lines": []}',
      '{"merchant_id": "3", "merchant_name": "x", "lines": [{"food_id": 1}]}',
      '{"merchant_id": 3, "merchant_name": "x", "lines": [{"food_id": 1, "name": "a", "price_sen": "1", "qty": 1}]}',
    ]) {
      test('corrupt storage starts empty: $bad', () async {
        final (c, _) = await _make({CartNotifier.storageKey: bad});
        expect(c.read(cartProvider).isEmpty, isTrue);
        _add(c, nasiLemak());
        expect(c.read(cartProvider).lines, hasLength(1));
      });
    }

    test('a stored quantity over the limit is clamped', () async {
      final (c, _) = await _make({
        CartNotifier.storageKey:
            '{"merchant_id": 3, "merchant_name": "x", "lines": '
            '[{"food_id": 1, "name": "a", "price_sen": 100, "qty": 500}]}',
      });
      expect(c.read(cartProvider).lines.single.qty, 20);
    });
  });
}
