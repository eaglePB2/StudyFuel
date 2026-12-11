// Needs the PF-P1 partner endpoints and the dev-only POST
// /dev/partner/demo-order route (APP_ENV=local), and the seeded
// merchant@studyfuel.test account. The camera cannot be driven on an
// emulator, so the scanner view is replaced; the typed-code path and the
// shared submit function are exercised for real.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/scanner/handover_submit.dart';
import 'package:studyfuel/features/merchant_orders/scanner/scanner_view.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';

import 'support/demo_order.dart';
import 'support/helpers.dart';

// The active list polls every 15 s, so allow two polls.
Future<void> _waitFor(WidgetTester tester, Finder finder) =>
    pumpUntilFound(tester, finder, timeout: const Duration(seconds: 40));

/// The active card of [order].
Finder _card(DemoOrder order) =>
    find.widgetWithText(SfPartnerOrderCard, order.code);

Finder _inCard(DemoOrder order, String label) =>
    find.descendant(of: _card(order), matching: find.text(label));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PF-P1 prepare, hand over by typed code and by token', (
    tester,
  ) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // No live camera on the emulator.
          scannerViewBuilderProvider.overrideWithValue(
            (context, onCode) => const SizedBox.expand(),
          ),
        ],
        child: const StudyfuelApp(),
      ),
    );

    // Log in as the seeded merchant.
    await _waitFor(tester, find.text('Welcome back'));
    await typeInto(tester, sfField('Email'), 'merchant@studyfuel.test');
    await typeInto(tester, sfField('Password'), 'merchant-password');
    await tapOn(tester, find.text('Log in'));
    await _waitFor(tester, find.byType(MerchantShell));

    // A new paid order shows up on the active list (by the next poll).
    final first = await createDemoOrder();
    await _waitFor(tester, _card(first));
    expect(_inCard(first, 'Start preparing'), findsOneWidget);

    // paid -> preparing -> ready, one tap each.
    await tapOn(tester, _inCard(first, 'Start preparing'));
    await _waitFor(tester, _inCard(first, 'Mark ready'));
    await tapOn(tester, _inCard(first, 'Mark ready'));
    await _waitFor(tester, _inCard(first, 'Hand over'));

    // Hand over by typing the six characters after SF-.
    await tapOn(tester, find.widgetWithText(SfButton, 'Scan'));
    await _waitFor(tester, find.text('Type code instead'));
    await tapOn(tester, find.text('Type code instead'));
    await typeInto(tester, find.byType(TextField), first.typedCode);
    await tapOn(tester, find.widgetWithText(SfButton, 'Hand over'));
    await _waitFor(tester, find.text('Handed over'));
    expect(find.text(first.code), findsWidgets);
    await tapOn(tester, find.text('Done'));

    // It is in History now, and gone from Active.
    await _waitFor(tester, find.text('Active'));
    await tapOn(tester, find.text('History'));
    await _waitFor(tester, find.text('#${first.code}'));
    await tapOn(tester, find.text('Active'));
    await pumpUntilGone(tester, _card(first));

    // A second order, handed over through the function the scanner calls
    // with a QR token.
    final second = await createDemoOrder();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(StudyfuelApp)),
    );
    final result = await container.read(handoverSubmitProvider)(
      pickupToken: second.pickupToken,
    );
    expect(result, isA<HandedOver>());
    expect((result as HandedOver).order.code, second.code);

    await tapOn(tester, find.text('History'));
    await _waitFor(tester, find.text('#${second.code}'));

    // Scanning the same QR again says it is already handed over.
    final again = await container.read(handoverSubmitProvider)(
      pickupToken: second.pickupToken,
    );
    expect(again, isA<AlreadyCollected>());
  });
}
