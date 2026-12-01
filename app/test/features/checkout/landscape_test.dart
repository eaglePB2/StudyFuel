import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/data/order.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

/// Phone landscape (800x360), alone and with 2.0x text: the pinned bars take
/// about 115dp, so the content must scroll and nothing may overflow.
const _cases = [(1.0, 'landscape'), (2.0, 'landscape at 2.0x text')];

Future<CheckoutHarness> _pump(
  WidgetTester t,
  FakeCheckoutRepository repo,
  double scale, {
  String start = '/checkout',
}) => pumpCheckoutApp(
  t,
  repo,
  cart: cartOf(lines: [nasiLemak(), tehTarik(qty: 3)]),
  start: start,
  textScale: scale,
  size: landscape,
);

Future<void> _pay(WidgetTester t) async {
  await t.tap(find.textContaining('Pay with PayPal'));
  await settle(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// The widget is on screen: inside the 800x360 window.
void _expectVisible(WidgetTester t, Finder f) {
  expect(f, findsOneWidget);
  final r = t.getRect(f);
  expect(r.top, greaterThanOrEqualTo(0));
  expect(r.bottom, lessThanOrEqualTo(360));
}

void main() {
  for (final (scale, name) in _cases) {
    group(name, () {
      testWidgets('cart: no overflow, content scrolls to the last line', (
        t,
      ) async {
        await _pump(t, FakeCheckoutRepository(), scale, start: '/student/cart');
        expect(t.takeException(), isNull);
        _expectVisible(t, find.textContaining('Checkout'));
        // One row: the bar leaves most of the window to the list.
        expect(t.getRect(find.byType(SfBottomActionBar)).height, lessThan(150));
        await scrollTo(t, find.text('Teh Tarik'));
        _expectVisible(t, find.text('Teh Tarik'));
        expect(t.takeException(), isNull);
      });

      testWidgets('checkout: no overflow, Pay visible, total reachable', (
        t,
      ) async {
        await _pump(t, FakeCheckoutRepository(), scale);
        expect(t.takeException(), isNull);
        _expectVisible(t, find.textContaining('Pay with PayPal'));
        await scrollTo(t, find.text('Total'));
        expect(find.text('Total'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('payment: PayPal web view page', (t) async {
        await _pump(t, FakeCheckoutRepository(), scale);
        await _pay(t);
        expect(find.textContaining('Fake PayPal'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('payment: PayPal failed to load', (t) async {
        await _pump(t, FakeCheckoutRepository(), scale);
        await _pay(t);
        await t.tap(find.text('Fail to load'));
        await settle(t);
        expect(find.text("Couldn't load PayPal"), findsOneWidget);
        _expectVisible(t, find.text('Cancel'));
        await scrollTo(t, find.text('Retry'));
        expect(t.takeException(), isNull);
      });

      testWidgets('payment: confirming', (t) async {
        final gate = Completer<Order>();
        final repo = FakeCheckoutRepository(onCapture: (_) => gate.future);
        await _pump(t, repo, scale);
        await _pay(t);
        await t.tap(find.text('Approve at PayPal'));
        await settle(t);
        expect(find.text('Confirming payment…'), findsOneWidget);
        await scrollTo(t, find.text('Confirming payment…'));
        expect(t.takeException(), isNull);
        gate.complete(paidOrderOf());
        await settle(t);
      });

      testWidgets('payment: failure', (t) async {
        final repo = FakeCheckoutRepository(
          onCapture: (_) async =>
              throw const ApiValidationException('x', code: 'payment_declined'),
        );
        await _pump(t, repo, scale);
        await _pay(t);
        await t.tap(find.text('Approve at PayPal'));
        await settle(t);
        expect(find.text("Payment didn't finish"), findsOneWidget);
        _expectVisible(t, find.text('Back to checkout'));
        await scrollTo(t, find.text('Try again'));
        expect(t.takeException(), isNull);
      });

      testWidgets('payment: success', (t) async {
        await _pump(t, FakeCheckoutRepository(), scale);
        await _pay(t);
        await t.tap(find.text('Approve at PayPal'));
        await settle(t);
        expect(find.text('Payment successful'), findsOneWidget);
        await scrollTo(t, find.text('Back to menu'));
        expect(find.text('Back to menu'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    });
  }
}
