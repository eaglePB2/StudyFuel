import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_state.dart';

import '../../support/auth_fixtures.dart' show jsonResponse;
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

Future<CheckoutHarness> _pump(
  WidgetTester t, {
  CartState? cart,
  FakeCheckoutRepository? repo,
}) => pumpCheckoutApp(
  t,
  repo ?? FakeCheckoutRepository(),
  cart: cart,
  start: '/student/cart',
);

Finder _increase(String name) => find.byTooltip('Increase quantity of $name');
Finder _decrease(String name) => find.byTooltip('Decrease quantity of $name');

void main() {
  testWidgets('empty cart shows the empty state; Browse menu goes home', (
    t,
  ) async {
    final h = await _pump(t, cart: const CartState());
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
    await t.tap(find.text('Browse menu'));
    await settle(t);
    expect(topPath(h.router), '/student/menu');
  });

  testWidgets('shows the stall, its open state, lines, prices and subtotal', (
    t,
  ) async {
    await _pump(t, cart: cartOf(lines: [nasiLemak(), tehTarik(qty: 3)]));
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Kopi Corner (demo)'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Nasi Lemak Ayam'), findsOneWidget);
    expect(find.text('RM 8.50 each'), findsOneWidget);
    expect(find.text('RM 17.00'), findsOneWidget);
    expect(find.text('Teh Tarik'), findsOneWidget);
    expect(find.text('RM 7.50'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('RM 24.50'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('the compact checkout bar announces the subtotal', (t) async {
    final handle = t.ensureSemantics();
    await pumpCheckoutApp(
      t,
      FakeCheckoutRepository(),
      cart: cartOf(lines: [nasiLemak(), tehTarik(qty: 3)]),
      start: '/student/cart',
      size: const Size(800, 360),
    );
    expect(
      find.bySemanticsLabel('Checkout, subtotal RM 24.50'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a stall that fails to load just has no pill', (t) async {
    final browse = browseAdapter({
      'GET /v1/merchants/3': (_) =>
          jsonResponse(500, {'message': 'boom', 'code': 'server_error'}),
    });
    await pumpCheckoutApp(
      t,
      FakeCheckoutRepository(),
      start: '/student/cart',
      browse: browse,
    );
    expect(find.text('Kopi Corner (demo)'), findsOneWidget);
    expect(find.byType(SfStatusPill), findsNothing);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('a closed stall shows Closed', (t) async {
    final browse = browseAdapter({
      'GET /v1/merchants/3': (_) =>
          jsonResponse(200, {'data': merchantJson(open: false)}),
    });
    await pumpCheckoutApp(
      t,
      FakeCheckoutRepository(),
      start: '/student/cart',
      browse: browse,
    );
    expect(find.text('Closed'), findsOneWidget);
  });

  testWidgets('the stepper changes quantity, price and subtotal', (t) async {
    final h = await _pump(t);
    await t.tap(_increase('Nasi Lemak Ayam'));
    await t.pump();
    expect(h.cart.lines.single.qty, 3);
    expect(find.text('RM 25.50'), findsNWidgets(2));
    await t.tap(_decrease('Nasi Lemak Ayam'));
    await t.pump();
    expect(h.cart.lines.single.qty, 2);
  });

  testWidgets('the stepper stops at 20', (t) async {
    await _pump(t, cart: cartOf(lines: [nasiLemak(qty: 20)]));
    final plus = t.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.add),
        matching: find.byType(IconButton),
      ),
    );
    expect(plus.onPressed, isNull);
  });

  testWidgets('stepping down to 0 removes the line and offers Undo', (t) async {
    final h = await _pump(
      t,
      cart: cartOf(lines: [nasiLemak(qty: 1), tehTarik()]),
    );
    await t.tap(_decrease('Nasi Lemak Ayam'));
    await t.pump();
    expect(h.cart.lines.map((l) => l.foodId), [44]);
    expect(find.text('Removed Nasi Lemak Ayam'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Undo'));
    await t.pump();
    expect(h.cart.lines.map((l) => l.foodId), [41, 44]);
    expect(h.cart.lines.first.qty, 1);
  });

  testWidgets('the remove button removes without the stepper, with Undo', (
    t,
  ) async {
    final h = await _pump(t, cart: cartOf(lines: [nasiLemak(), tehTarik()]));
    expect(find.byTooltip('Remove Teh Tarik'), findsOneWidget);
    await t.tap(find.byTooltip('Remove Teh Tarik'));
    await t.pump();
    expect(h.cart.lines.map((l) => l.foodId), [41]);
    expect(find.text('Teh Tarik'), findsNothing);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Undo'));
    await t.pump();
    expect(h.cart.lines.map((l) => l.foodId), [41, 44]);
  });

  testWidgets('the Undo snackbar sits above the Checkout bar, not over it', (
    t,
  ) async {
    await _pump(t, cart: cartOf(lines: [nasiLemak(), tehTarik()]));
    await t.tap(find.byTooltip('Remove Teh Tarik'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final snack = t.getRect(find.byType(SnackBar));
    final bar = t.getRect(find.byType(SfBottomActionBar));
    expect(snack.bottom, lessThanOrEqualTo(bar.top));
    // The primary action stays hittable while the snackbar is up.
    await t.tap(find.text('Checkout'));
    await settle(t);
    expect(find.text('Self-pickup'), findsOneWidget);
  });

  testWidgets('removing the only line shows the empty state; Undo returns it', (
    t,
  ) async {
    final h = await _pump(t);
    await t.tap(find.byTooltip('Remove Nasi Lemak Ayam'));
    await t.pump();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(h.cart.isEmpty, isTrue);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Undo'));
    await t.pump();
    expect(find.text('Your cart is empty'), findsNothing);
    expect(h.cart.merchantId, 3);
    expect(find.text('Nasi Lemak Ayam'), findsOneWidget);
    await settle(t);
  });

  testWidgets('Checkout opens the checkout screen', (t) async {
    final h = await _pump(t);
    await t.tap(find.text('Checkout'));
    await settle(t);
    expect(topPath(h.router), '/checkout');
    expect(find.text('Self-pickup'), findsOneWidget);
  });

  testWidgets('works at 2.0x text without overflow', (t) async {
    await pumpCheckoutApp(
      t,
      FakeCheckoutRepository(),
      cart: cartOf(lines: [nasiLemak(), tehTarik(qty: 3)]),
      start: '/student/cart',
      textScale: 2.0,
    );
    await t.pump();
  });

  testWidgets('the Subtotal amount is right-aligned with the Checkout button', (
    t,
  ) async {
    await _pump(t, cart: cartOf(lines: [nasiLemak()]));
    expect(
      t.getTopRight(find.byType(SfPrice).last).dx,
      t.getTopRight(find.byType(SfButton)).dx,
    );
  });
}
