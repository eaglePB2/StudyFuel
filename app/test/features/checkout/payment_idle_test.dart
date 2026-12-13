import 'package:flutter_test/flutter_test.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

void main() {
  testWidgets('/checkout/pay with no payment in progress goes to checkout', (
    t,
  ) async {
    final h = await pumpCheckoutApp(
      t,
      FakeCheckoutRepository(),
      start: '/checkout/pay',
    );
    await settle(t);
    expect(topPath(h.router), '/checkout');
    expect(find.text('Checkout'), findsOneWidget);
  });
}
