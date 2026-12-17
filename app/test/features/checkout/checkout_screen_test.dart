import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

Future<CheckoutHarness> _pump(
  WidgetTester t,
  FakeCheckoutRepository repo, {
  CartState? cart,
  double textScale = 1.0,
}) => pumpCheckoutApp(t, repo, cart: cart, textScale: textScale);

FakeCheckoutRepository _quoting(Map<String, dynamic> json) =>
    FakeCheckoutRepository(onQuote: (_) async => Quote.fromJson(json));

SfButton _pay(WidgetTester t) => t.widget<SfButton>(
  find.byWidgetPredicate(
    (w) => w is SfButton && w.label.startsWith('Pay ·'),
  ),
);

Map<String, dynamic> _soldOutQuote() => quoteJson(
  lines: [
    quoteLineJson(),
    quoteLineJson(
      foodId: 44,
      name: 'Teh Tarik',
      price: 250,
      qty: 1,
      stock: 0,
      problem: 'sold_out',
    ),
  ],
);

void main() {
  testWidgets('quotes on open and shows pickup, lines, total and Pay', (
    t,
  ) async {
    final repo = FakeCheckoutRepository();
    await _pump(t, repo);
    expect(repo.count('quote'), 1);
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Self-pickup'), findsOneWidget);
    expect(find.text('Kopi Corner (demo)'), findsOneWidget);
    expect(find.text('Ready about 30 min after payment'), findsOneWidget);
    expect(find.text('Invoice summary'), findsOneWidget);
    expect(find.text('Nasi Lemak Ayam'), findsOneWidget);
    expect(find.text('2 × RM 8.50'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Pay · RM 17.00'), findsOneWidget);
    expect(find.textContaining('PayPal'), findsNothing);
    expect(_pay(t).onPressed, isNotNull);
    expect(find.byType(SfInlineBanner), findsNothing);
  });

  testWidgets('shows a labelled skeleton while quoting', (t) async {
    final gate = Completer<Quote>();
    await _pump(t, FakeCheckoutRepository(onQuote: (_) => gate.future));
    expect(find.bySemanticsLabel('Loading checkout'), findsOneWidget);
    expect(find.byType(SfSkeleton), findsWidgets);
    expect(find.textContaining('Pay with'), findsNothing);
    gate.complete(quoteOf());
    await settle(t);
    expect(find.text('Pay · RM 17.00'), findsOneWidget);
  });

  testWidgets('a network error shows copy and Try again that recovers', (
    t,
  ) async {
    var fail = true;
    final repo = FakeCheckoutRepository(
      onQuote: (_) async =>
          fail ? throw const ApiNetworkException() : quoteOf(),
    );
    await _pump(t, repo);
    expect(
      find.text(
        'Could not reach the server. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Pay with'), findsNothing);
    fail = false;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.text('Pay · RM 17.00'), findsOneWidget);
    expect(repo.count('quote'), 2);
  });

  testWidgets('a server error and a missing stall have their own copy', (
    t,
  ) async {
    await _pump(
      t,
      FakeCheckoutRepository(
        onQuote: (_) async => throw const ApiServerException(500),
      ),
    );
    expect(
      find.text('Something went wrong on our side. Please try again shortly.'),
      findsOneWidget,
    );
    await _pump(
      t,
      FakeCheckoutRepository(
        onQuote: (_) async => throw const ApiUnknownException('x', 'not_found'),
      ),
    );
    expect(find.textContaining("couldn't find that stall"), findsOneWidget);
  });

  testWidgets('pull to refresh quotes again', (t) async {
    final repo = FakeCheckoutRepository();
    await _pump(t, repo);
    await t.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await settle(t);
    await t.pump(const Duration(seconds: 1));
    expect(repo.count('quote'), 2);
  });

  testWidgets('an empty cart shows the empty state, no quote', (t) async {
    final repo = FakeCheckoutRepository();
    await _pump(t, repo, cart: const CartState());
    expect(repo.count('quote'), 0);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.textContaining('Pay with'), findsNothing);
  });

  group('line problems', () {
    testWidgets('sold out: offers Remove only, blocks Pay; Remove fixes it', (
      t,
    ) async {
      final repo = FakeCheckoutRepository(
        onQuote: (cart) async => Quote.fromJson(
          cart.lines.length == 1 ? quoteJson() : _soldOutQuote(),
        ),
      );
      final h = await _pump(
        t,
        repo,
        cart: cartOf(lines: [nasiLemak(), tehTarik()]),
      );
      expect(find.text('Sold out'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      expect(find.textContaining('Set to'), findsNothing);
      expect(find.byTooltip('Remove Teh Tarik'), findsOneWidget);
      expect(_pay(t).onPressed, isNull);
      await t.tap(find.text('Remove'));
      await settle(t);
      expect(h.cart.lines.map((l) => l.foodId), [41]);
      expect(repo.count('quote'), 2);
      expect(find.text('Sold out'), findsNothing);
      expect(_pay(t).onPressed, isNotNull);
    });

    testWidgets('insufficient stock: Set to {stock} fixes the quantity', (
      t,
    ) async {
      final repo = FakeCheckoutRepository(
        onQuote: (cart) async => Quote.fromJson(
          cart.lines.single.qty == 2
              ? quoteJson(
                  lines: [
                    quoteLineJson(problem: 'insufficient_stock', stock: 1),
                  ],
                  total: 0,
                )
              : quoteJson(lines: [quoteLineJson(qty: 1)], total: 850),
        ),
      );
      final h = await _pump(t, repo);
      expect(find.text('Only 1 left'), findsOneWidget);
      expect(find.text('Set to 1'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      expect(_pay(t).onPressed, isNull);
      await t.tap(find.text('Set to 1'));
      await settle(t);
      expect(h.cart.lines.single.qty, 1);
      expect(find.text('Only 1 left'), findsNothing);
      expect(find.text('Pay · RM 8.50'), findsOneWidget);
      expect(_pay(t).onPressed, isNotNull);
    });

    testWidgets('unavailable: name from the cart, Remove only', (t) async {
      final repo = _quoting(
        quoteJson(
          lines: [
            quoteLineJson(
              foodId: 44,
              name: null,
              price: null,
              qty: 1,
              stock: 0,
              problem: 'unavailable',
            ),
          ],
          total: 0,
        ),
      );
      await _pump(t, repo, cart: cartOf(lines: [tehTarik()]));
      expect(find.text('Teh Tarik'), findsOneWidget);
      expect(find.text('No longer available'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      expect(find.textContaining('Set to'), findsNothing);
      expect(_pay(t).onPressed, isNull);
    });

    testWidgets('removing the last line leaves the empty state', (t) async {
      final repo = _quoting(
        quoteJson(
          lines: [quoteLineJson(problem: 'sold_out', stock: 0)],
          total: 0,
        ),
      );
      final h = await _pump(t, repo);
      await t.tap(find.text('Remove'));
      await settle(t);
      expect(h.cart.isEmpty, isTrue);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(repo.count('quote'), 1);
    });
  });

  group('blocking', () {
    for (final (code, copy) in [
      (
        'merchant_closed',
        'This stall is closed right now. You can order when it opens.',
      ),
      ('merchant_paused', 'This stall has paused new orders. Try again soon.'),
      (
        'closing_soon',
        'This stall is about to close and is not taking new orders. Try again '
            'when it reopens.',
      ),
      ('merchant_unavailable', 'This stall is not available right now.'),
    ]) {
      testWidgets('$code shows an error banner and disables Pay', (t) async {
        await _pump(t, _quoting(quoteJson(blocking: code)));
        expect(find.text(copy), findsOneWidget);
        final banner = t.widget<SfInlineBanner>(find.byType(SfInlineBanner));
        expect(banner.variant, SfBannerVariant.error);
        expect(_pay(t).onPressed, isNull);
      });
    }
  });

  group('price updated', () {
    testWidgets('flags the line, refreshes the cache, keeps the note', (
      t,
    ) async {
      final repo = FakeCheckoutRepository();
      final h = await _pump(
        t,
        repo,
        cart: cartOf(lines: [nasiLemak(price: 800)]),
      );
      expect(find.text('Price updated'), findsOneWidget);
      expect(find.text('2 × RM 8.50'), findsOneWidget);
      expect(h.cart.lines.single.cachedPriceSen, 850);
      // A second quote has no difference any more, but the note stays.
      await t.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await settle(t);
      await t.pump(const Duration(seconds: 1));
      expect(repo.count('quote'), 2);
      expect(find.text('Price updated'), findsOneWidget);
    });

    testWidgets('no note when the price is the same', (t) async {
      await _pump(t, FakeCheckoutRepository());
      expect(find.text('Price updated'), findsNothing);
    });
  });

  testWidgets('can_order false from the server keeps Pay disabled', (t) async {
    await _pump(t, _quoting(quoteJson(canOrder: false)));
    expect(_pay(t).onPressed, isNull);
  });

  testWidgets('works at 2.0x text without overflow', (t) async {
    await _pump(
      t,
      _quoting(_soldOutQuote()),
      cart: cartOf(lines: [nasiLemak(), tehTarik()]),
      textScale: 2.0,
    );
    await scrollTo(t, find.text('Sold out'));
    expect(find.text('Sold out'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('an invalid cart says remove items and offers Back to cart, '
      'not Try again', (t) async {
    final repo = FakeCheckoutRepository(
      onQuote: (_) async =>
          throw const ApiValidationException('The given data was invalid.'),
    );
    final h = await _pump(t, repo);
    expect(
      find.text(
        "Your cart isn't valid. Remove items you don't need and try again.",
      ),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);
    await t.tap(find.text('Back to cart'));
    await settle(t);
    expect(topPath(h.router), '/student/cart');
    expect(repo.count('quote'), 1);
  });

  testWidgets('the Total amount is right-aligned like the line prices', (
    t,
  ) async {
    await _pump(t, FakeCheckoutRepository());
    final prices = find.byType(SfPrice);
    expect(t.getTopRight(prices.last).dx, t.getTopRight(prices.first).dx);
  });
}
