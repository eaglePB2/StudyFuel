// Needs the PF-P3 partner store endpoints (docs/api/partner-store-v1.md) and
// the seeded merchant@studyfuel.test account. The photo step is skipped: the
// gallery cannot be driven on an emulator. The seed shop is left as found:
// description, hours and pause are restored in a `finally`, through the app's
// own authenticated client, even when an assertion fails.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store_repository.dart';

import 'support/helpers.dart';

Finder _byKey(String key) => find.byKey(Key(key));

/// The text input inside the widget with [key].
Finder _input(String key) =>
    find.descendant(of: _byKey(key), matching: find.byType(TextField));

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Map<String, dynamic> _hoursJson(PartnerStore s) => {
  'hours': [
    for (final h in s.hours)
      {
        'weekday': h.weekday,
        'opens_at': h.opensAt,
        'closes_at': h.closesAt,
        'break_starts_at': h.breakStartsAt,
        'break_ends_at': h.breakEndsAt,
      },
  ],
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PF-P3 edit description and hours, pause and resume', (
    tester,
  ) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const StudyfuelApp(),
      ),
    );

    // Log in as the seeded merchant.
    await pumpUntilFound(tester, find.text('Welcome back'));
    await typeInto(tester, sfField('Email'), 'merchant@studyfuel.test');
    await typeInto(tester, sfField('Password'), 'merchant-password');
    await tapOn(tester, find.text('Log in'));
    await pumpUntilFound(tester, find.byType(MerchantShell));

    // Remember the shop as found, to put it back at the end.
    final repo = ProviderScope.containerOf(
      tester.element(find.byType(MerchantShell)),
    ).read(partnerStoreRepositoryProvider);
    final original = await repo.get();
    final hoursBefore = _hoursJson(original)['hours'] as List<dynamic>;

    try {
      // The Orders chip is there and says the stall takes orders.
      await pumpUntilFound(tester, _byKey('pause-chip'));
      await pumpUntilFound(tester, find.text('Taking orders'));

      // Store tab: edit the description.
      await tapOn(tester, _tab('Store'));
      await pumpUntilFound(tester, _byKey('store-description'));
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final description = 'IT description $stamp';
      await typeInto(tester, _input('store-description'), description);
      await tapOn(tester, _byKey('store-save'));
      await pumpUntilFound(tester, find.text('Store details saved'));
      expect((await repo.get()).description, description);

      // Hours: add a break to one day. The first closed day starts at the
      // default 08:00-17:00 (the break default 13:00-14:00 fits); with no
      // closed day, Sunday as it is.
      await tapOn(tester, _byKey('store-hours-row'));
      await pumpUntilFound(tester, _byKey('hours-save'));
      var day = 7;
      for (var d = 1; d <= 7; d++) {
        final closed = find.descendant(
          of: _byKey('hours-day-$d'),
          matching: find.text('Closed'),
        );
        if (closed.evaluate().isNotEmpty) {
          day = d;
          await tapOn(tester, _byKey('hours-open-$d'));
          break;
        }
      }
      final breakSwitch = tester.widget<SwitchListTile>(
        _byKey('hours-break-$day'),
      );
      if (!breakSwitch.value) await tapOn(tester, _byKey('hours-break-$day'));
      await tapOn(tester, _byKey('hours-save'));
      await pumpUntilFound(tester, find.text('Hours saved'));
      final saved = (await repo.get()).hours.firstWhere(
        (h) => h.weekday == day,
      );
      expect(saved.breakStartsAt, isNotNull);

      // Pause 15 minutes from the Store tab; the Orders chip agrees.
      await tapOn(tester, _byKey('pause-card-button'));
      await pumpUntilFound(tester, find.text('New orders'));
      await tapOn(tester, _byKey('pause-15'));
      await pumpUntilFound(tester, find.textContaining('Paused · until'));
      await tapOn(tester, _tab('Orders'));
      await pumpUntilFound(
        tester,
        find.descendant(
          of: _byKey('pause-chip'),
          matching: find.textContaining('Paused · until'),
        ),
      );

      // Resume from the chip.
      await tapOn(tester, _byKey('pause-chip'));
      await pumpUntilFound(tester, _byKey('pause-resume'));
      await tapOn(tester, _byKey('pause-resume'));
      await pumpUntilFound(
        tester,
        find.descendant(
          of: _byKey('pause-chip'),
          matching: find.text('Taking orders'),
        ),
      );
    } finally {
      // Best effort. An error here must not replace the one that failed the test (a dead API would hide the real cause).
      try {
        await repo.update({'description': original.description});
        await repo.setHours(hoursBefore.cast<Map<String, dynamic>>());
        await repo.resume();
      } on Object catch (e) {
        // ignore: avoid_print
        print('cleanup failed (kept the shop as the test left it): $e');
      }
    }
  });
}
