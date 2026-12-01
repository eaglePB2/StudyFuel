// NOT RUN: needs the merged backend and a way to drive `orders:dev-advance`
// from outside the device (see support/advance_order.dart). Open question for
// the manager: a dev-only HTTP hook would be a contract change, so
// `advanceOrder` is a stub that throws. The test is split into phases so a
// host-side driver can be slotted in at the marked points.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import 'support/advance_order.dart';
import 'support/fake_paypal_page.dart';
import 'support/helpers.dart';

Finder _foodCard(String name) =>
    find.byWidgetPredicate((w) => w is SfFoodCard && w.name == name);

Finder _merchantCard(String name) =>
    find.byWidgetPredicate((w) => w is SfMerchantCard && w.name == name);

// Order details poll every 15 s, so allow two polls.
Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 40));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P5 order, track, pick up, rate and review', (tester) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          paymentWebViewBuilderProvider.overrideWithValue(
            (spec) => FakePayPalPage(spec: spec),
          ),
        ],
        child: const StudyfuelApp(),
      ),
    );
    await _waitFor(tester, find.text('Welcome back'));
    await registerFreshStudent(tester);
    await _waitFor(tester, find.byType(StudentShell));

    // Phase 1: place an order at Midnight Bites (demo), the all-day stall.
    await _waitFor(tester, _merchantCard('Midnight Bites (demo)'));
    await tapOn(tester, _merchantCard('Midnight Bites (demo)'));
    await _waitFor(tester, find.text('Opening hours'));
    await _waitFor(tester, _foodCard('Cheese Fries'));
    await tapOn(tester, _foodCard('Cheese Fries'));
    await _waitFor(tester, find.text('Add to cart · RM 6.00'));
    await tapOn(tester, find.text('Add to cart · RM 6.00'));
    await _waitFor(tester, find.text('Added to cart'));
    await tapOn(tester, find.text('View cart'));
    await _waitFor(tester, find.text('Subtotal'));
    await tapOn(tester, find.text('Checkout'));
    await _waitFor(tester, find.text('Invoice summary'));
    await tapOn(tester, find.text('Pay with PayPal · RM 6.00'));
    await _waitFor(tester, find.text('Approve on fake PayPal'));
    await tapOn(tester, find.text('Approve on fake PayPal'));
    await _waitFor(tester, find.text('Payment successful'));
    final codeText = tester.widget<SelectableText>(
      find.byWidgetPredicate(
        (w) =>
            w is SelectableText &&
            RegExp(r'^SF-[A-Z0-9]{6}$').hasMatch(w.data ?? ''),
      ),
    );
    final code = codeText.data!;

    // Phase 2: the order page shows "received" with a QR.
    await tapOn(tester, find.text('View order'));
    await _waitFor(tester, find.text('#$code'));
    expect(find.text('Order received'), findsWidgets);
    expect(find.byType(SfQrPanel), findsOneWidget);

    // [host advances to preparing, then ready]
    await advanceOrder(code, 'preparing');
    await advanceOrder(code, 'ready');

    // Phase 3: the poll picks it up: banner, QR still shown.
    await _waitFor(
      tester,
      find.text('Ready! Show this code at Midnight Bites (demo).'),
    );
    expect(find.byType(SfQrPanel), findsOneWidget);

    // [host advances to collected]
    await advanceOrder(code, 'collected');

    // Phase 4: no QR any more; rate the line with a comment.
    await _waitFor(tester, find.text('Save rating'));
    expect(find.byType(SfQrPanel), findsNothing);
    final stars = find.descendant(
      of: find.byType(SfRatingInput),
      matching: find.byType(InkResponse),
    );
    await tapOn(tester, stars.at(4));
    await typeInto(tester, sfField('Comment (optional)'), 'Crispy and hot');
    await tapOn(tester, find.text('Save rating'));
    await _waitFor(tester, find.text('Edit'));

    // Phase 5: the review is on the food page.
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.text('Menu'));
    await _waitFor(tester, _merchantCard('Midnight Bites (demo)'));
    await tapOn(tester, _merchantCard('Midnight Bites (demo)'));
    await _waitFor(tester, _foodCard('Cheese Fries'));
    await tapOn(tester, _foodCard('Cheese Fries'));
    await _waitFor(tester, find.text('Add to cart · RM 6.00'));
    final review = find.text('Crispy and hot');
    await tester.scrollUntilVisible(
      review,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(review, findsOneWidget);
  });
}
