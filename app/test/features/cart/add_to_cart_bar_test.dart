import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_state.dart';

import '../../support/auth_fixtures.dart' show jsonResponse;
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

typedef _Routes = Map<String, ResponseBody Function(RequestOptions o)>;

_Routes _food(Map<String, dynamic> json) => {
  'GET /v1/foods/41': (_) => jsonResponse(200, {'data': json}),
};

const _plus = 'Increase quantity of Nasi Lemak 41';

Future<CheckoutHarness> _pump(
  WidgetTester t, {
  CartState cart = const CartState(),
  _Routes over = const {},
  double textScale = 1.0,
}) async {
  final h = await pumpCheckoutApp(
    t,
    FakeCheckoutRepository(),
    cart: cart,
    start: '/foods/41',
    browse: browseAdapter(over),
    textScale: textScale,
  );
  await settle(t);
  return h;
}

Finder get _button => find.byType(SfButton);

SfButton _sfButton(WidgetTester t) => t.widget<SfButton>(_button);

CartState _otherStallCart() =>
    cartOf(merchantId: 4, merchant: 'Teh Stall (demo)', lines: [tehTarik()]);

void main() {
  testWidgets('shows a stepper from 1 and the line total on the button', (
    t,
  ) async {
    await _pump(t);
    expect(find.byType(SfQuantityStepper), findsOneWidget);
    expect(find.text('Add to cart · RM 8.50'), findsOneWidget);
    await t.tap(find.byTooltip(_plus));
    await t.pump();
    expect(find.text('Add to cart · RM 17.00'), findsOneWidget);
  });

  testWidgets('the stepper stops at the stock (4 in the fixture)', (t) async {
    await _pump(t);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byTooltip(_plus));
      await t.pump();
    }
    expect(find.text('Add to cart · RM 34.00'), findsOneWidget);
  });

  testWidgets('the stepper stops at 20 when stock is higher', (t) async {
    await _pump(t, over: _food({...foodJson(), 'stock': 50}));
    for (var i = 0; i < 25; i++) {
      await t.tap(find.byTooltip(_plus));
      await t.pump();
    }
    expect(find.text('Add to cart · RM 170.00'), findsOneWidget);
  });

  testWidgets('the stepper does not go below 1', (t) async {
    await _pump(t);
    final minus = t.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.remove),
        matching: find.byType(IconButton),
      ),
    );
    expect(minus.onPressed, isNull);
  });

  testWidgets('Add puts the line in the cart and offers View cart', (t) async {
    final h = await _pump(t);
    await t.tap(find.byTooltip(_plus));
    await t.pump();
    await t.tap(_button);
    await t.pump(const Duration(milliseconds: 400));
    expect(h.cart.merchantId, 3);
    expect(h.cart.merchantName, 'Kopi Corner (demo)');
    final line = h.cart.lines.single;
    expect(
      (line.foodId, line.name, line.cachedPriceSen, line.qty),
      (41, 'Nasi Lemak 41', 850, 2),
    );
    expect(find.text('Added to cart'), findsOneWidget);
    expect(find.text('View cart'), findsOneWidget);
    // Now it is in the cart, so the button turns into "Update cart".
    expect(find.text('Update cart'), findsOneWidget);
  });

  testWidgets('View cart goes to the cart tab', (t) async {
    final h = await _pump(t);
    await t.tap(_button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    await t.tap(find.text('View cart'));
    await t.pumpAndSettle();
    expect(topPath(h.router), '/student/cart');
    expect(find.text('Nasi Lemak 41'), findsOneWidget);
  });

  testWidgets('a food already in the cart starts at its quantity and updates', (
    t,
  ) async {
    final h = await _pump(
      t,
      cart: cartOf(
        lines: const [
          CartLine(
            foodId: 41,
            name: 'Nasi Lemak 41',
            cachedPriceSen: 800,
            qty: 3,
          ),
        ],
      ),
    );
    expect(find.text('Update cart'), findsOneWidget);
    // Stepper starts at the cart quantity: 3 -> 2 after one tap on minus.
    await t.tap(find.byTooltip('Decrease quantity of Nasi Lemak 41'));
    await t.pump();
    await t.tap(_button);
    await t.pump(const Duration(milliseconds: 400));
    final line = h.cart.lines.single;
    expect(line.qty, 2);
    expect(line.cachedPriceSen, 850);
    expect(find.text('Cart updated'), findsOneWidget);
  });

  testWidgets('another stall asks first; Cancel keeps the cart', (t) async {
    final h = await _pump(t, cart: _otherStallCart());
    await t.tap(_button);
    await t.pumpAndSettle();
    expect(find.text('Start a new cart?'), findsOneWidget);
    expect(
      find.text(
        'Your cart has food from Teh Stall (demo). Adding this clears it.',
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(h.cart.merchantId, 4);
    expect(h.cart.lines.single.foodId, 44);
    expect(find.text('Added to cart'), findsNothing);
  });

  testWidgets('another stall: Start new cart replaces it', (t) async {
    final h = await _pump(t, cart: _otherStallCart());
    await t.tap(_button);
    await t.pumpAndSettle();
    await t.tap(find.text('Start new cart'));
    await t.pump(const Duration(milliseconds: 400));
    expect(h.cart.merchantId, 3);
    expect(h.cart.lines.map((l) => l.foodId), [41]);
    expect(find.text('Added to cart'), findsOneWidget);
  });

  testWidgets('sold out: disabled and says why', (t) async {
    await _pump(t, over: _food(foodJson(available: false)));
    expect(_sfButton(t).label, 'Sold out');
    expect(_sfButton(t).onPressed, isNull);
  });

  testWidgets('stall closed: disabled and says why', (t) async {
    await _pump(t, over: _food(foodJson(merchantOpen: false)));
    expect(_sfButton(t).label, 'Stall closed');
    expect(_sfButton(t).onPressed, isNull);
  });

  testWidgets('the Added to cart snackbar sits above the bar', (t) async {
    await _pump(t);
    await t.tap(_button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final snack = t.getRect(find.byType(SnackBar));
    final bar = t.getRect(find.byType(SfBottomActionBar));
    expect(snack.bottom, lessThanOrEqualTo(bar.top));
  });

  testWidgets('the snackbar expires, is not persistent, has a close icon', (
    t,
  ) async {
    await _pump(t);
    await t.tap(_button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final snack = t.widget<SnackBar>(find.byType(SnackBar));
    expect(snack.persist, isFalse);
    expect(snack.showCloseIcon, isTrue);
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Added to cart'), findsNothing);
  });

  testWidgets('the close icon dismisses it', (t) async {
    await _pump(t);
    await t.tap(_button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(find.text('Added to cart'), findsNothing);
  });

  testWidgets('works at 2.0x text without overflow', (t) async {
    await _pump(t, textScale: 2.0);
    expect(find.byType(SfButton), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a 21st distinct food is not added and says why', (t) async {
    final h = await _pump(
      t,
      cart: cartOf(
        lines: [
          for (var i = 0; i < CartState.maxLines; i++)
            CartLine(
              foodId: 100 + i,
              name: 'Food $i',
              cachedPriceSen: 100,
              qty: 1,
            ),
        ],
      ),
    );
    await t.tap(_button);
    await t.pump(const Duration(milliseconds: 400));
    expect(h.cart.lines, hasLength(20));
    expect(h.cart.lineFor(41), isNull);
    expect(find.text('Added to cart'), findsNothing);
    expect(
      find.text(
        'Your cart is full (20 foods). Remove one in your cart to add this.',
      ),
      findsOneWidget,
    );
    expect(find.text('View cart'), findsOneWidget);
  });
}
