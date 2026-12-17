import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

import 'support/fake_paypal_page.dart';
import 'support/helpers.dart';

Finder _foodCard(String name) =>
    find.byWidgetPredicate((w) => w is SfFoodCard && w.name == name);

Finder _merchantCard(String name) =>
    find.byWidgetPredicate((w) => w is SfMerchantCard && w.name == name);

Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 30));

/// A time label of the slot wheel (a label like 12:30, not "Full").
Finder _timeChip() => find.descendant(
  of: find.byType(SfSlotWheel),
  matching: find.byWidgetPredicate(
    (w) => w is Text && RegExp(r'^\d{2}:\d{2}$').hasMatch(w.data ?? ''),
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P7 pick a pickup time and pay against the real backend', (
    tester,
  ) async {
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

    // ASAP first; Pick a time preselects the first free time, a tap changes it.
    await tapOn(tester, find.text('Pick a time'));
    await _waitFor(tester, find.textContaining('Pickup at '));
    await tapOn(tester, _timeChip().first);
    await _waitFor(tester, find.textContaining('Pickup at '));

    await tapOn(tester, find.text('Pay · RM 6.00'));
    await _waitFor(tester, find.text('Approve on fake PayPal'));
    await tapOn(tester, find.text('Approve on fake PayPal'));
    await _waitFor(tester, find.text('Payment successful'));
  });
}
