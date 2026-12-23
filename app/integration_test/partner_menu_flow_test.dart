// Needs the PF-P2 partner menu endpoints (docs/api/partner-menu-v1.md) and
// the seeded merchant@studyfuel.test account, plus a seeded `rice` tag. The
// photo step is skipped: the gallery cannot be driven on an emulator.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/merchant_menu/menu_food_row.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';

import 'support/helpers.dart';

// Backend dependency (AF-P2): `php artisan studyfuel:demo-admin-hide` (dev
// hook, local only; tools/integration/run.mjs runs it for this file only,
// because browse_flow needs the food visible). It hides the first food of the
// merchant's demo shop.
const _seededHiddenFood = 'Kopi O';

Finder _byKey(String key) => find.byKey(Key(key));

/// The text input inside the widget with [key].
Finder _input(String key) =>
    find.descendant(of: _byKey(key), matching: find.byType(TextField));

Finder _row(String name) => find.widgetWithText(MenuFoodRow, name);

Finder _inRow(String name, Finder what) =>
    find.descendant(of: _row(name), matching: what);

/// The row's switch once it takes taps again: while a toggle's PATCH is in
/// flight the app already shows the new state but the switch is disabled.
Finder _enabledSwitch(String name) => _inRow(
  name,
  find.byWidgetPredicate((w) => w is Switch && w.onChanged != null),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PF-P2 add, edit, switch, quick stock and delete a food', (
    tester,
  ) async {
    await const SecureTokenStore().clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // A name no other run shares. Tags allow letters and digits only.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final name = 'IT Food $stamp';
    final newTag = 'itnew${stamp % 1000000}';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const StudyfuelApp(),
      ),
    );

    // Log in as the seeded merchant, open the Menu tab.
    await pumpUntilFound(tester, find.text('Welcome back'));
    await typeInto(tester, sfField('Email'), 'merchant@studyfuel.test');
    await typeInto(tester, sfField('Password'), 'merchant-password');
    await tapOn(tester, find.text('Log in'));
    await pumpUntilFound(tester, find.byType(MerchantShell));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    await pumpUntilFound(tester, _byKey('menu-add-food'));

    // Narrow the list to this run's food so it is always on screen.
    await typeInto(
      tester,
      find.descendant(
        of: find.byType(SfSearchBar),
        matching: find.byType(TextField),
      ),
      name,
    );

    // Add: name, price, stock 3, one existing tag, one new tag.
    await tapOn(tester, _byKey('menu-add-food'));
    await typeInto(tester, _input('food-name'), name);
    await typeInto(tester, _input('food-price'), '8.50');
    await typeInto(tester, _input('food-stock'), '3');
    await typeInto(tester, sfField('Add a tag'), 'rice');
    await pumpUntilFound(tester, _byKey('food-tag-suggestion-rice'));
    await tapOn(tester, _byKey('food-tag-suggestion-rice'));
    await typeInto(tester, sfField('Add a tag'), newTag);
    await pumpUntilFound(tester, _byKey('food-tag-create'));
    await tapOn(tester, _byKey('food-tag-create'));
    await pumpUntilFound(tester, _byKey('food-tag-1'));
    await tapOn(tester, _byKey('food-save'));

    // Stock 3 is low: badge on the row, banner above the list.
    await pumpUntilFound(tester, _row(name));
    expect(_inRow(name, find.text('3 left')), findsOneWidget);
    expect(_inRow(name, find.text('Low')), findsOneWidget);
    expect(_byKey('menu-low-stock-banner'), findsOneWidget);

    // Edit the price.
    await tapOn(tester, _inRow(name, find.text(name)));
    await pumpUntilFound(tester, _byKey('food-save'));
    await typeInto(tester, _input('food-price'), '9.00');
    await tapOn(tester, _byKey('food-save'));
    await pumpUntilFound(tester, _inRow(name, find.text('RM 9.00')));

    // Off the menu and back on.
    await tapOn(tester, _enabledSwitch(name));
    await pumpUntilFound(tester, _inRow(name, find.text('Off menu')));
    await pumpUntilFound(tester, _enabledSwitch(name));
    await tapOn(tester, _enabledSwitch(name));
    await pumpUntilGone(tester, _inRow(name, find.text('Off menu')));

    // Quick stock to 20: the Low badge goes. Opened from the overflow menu:
    // after a simulated tester.longPress the next row tap never reaches the
    // row, although the same sequence done by hand on the emulator works
    // (long-press is covered by the widget tests).
    await tapOn(tester, find.byTooltip('More actions for $name'));
    await tapOn(tester, find.text('Quick stock'));
    await pumpUntilFound(tester, find.text('Update stock'));
    await typeInto(tester, sfField('Stock'), '20');
    await tapOn(tester, find.text('Update stock'));
    await pumpUntilFound(tester, _inRow(name, find.text('20 left')));
    expect(_inRow(name, find.text('Low')), findsNothing);
    // The sheet is still animating out when the row updates.
    await pumpUntilGone(tester, find.text('Update stock'));

    // Delete through the form, with the confirm dialog.
    await tapOn(tester, _inRow(name, find.text(name)));
    await pumpUntilFound(tester, _byKey('food-delete'));
    await tapOn(tester, _byKey('food-delete'));
    await tapOn(tester, _byKey('food-delete-confirm'));
    // The form covers the list, and finders skip the covered (off-stage)
    // route, so the row looks "gone" while the form is still open and before
    // the DELETE is even sent. Wait for the list to be back first.
    await pumpUntilFound(tester, _byKey('menu-add-food'));
    await pumpUntilGone(tester, _row(name));
  });

  testWidgets('AF-P2 an admin-hidden food shows its badge in the Menu', (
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
    await pumpUntilFound(tester, find.text('Welcome back'));
    await typeInto(tester, sfField('Email'), 'merchant@studyfuel.test');
    await typeInto(tester, sfField('Password'), 'merchant-password');
    await tapOn(tester, find.text('Log in'));
    await pumpUntilFound(tester, find.byType(MerchantShell));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Menu'),
      ),
    );
    // The list is lazy: the seeded food may be below the fold. The chip row
    // scrolls sideways too, so look for the vertical list, and wait for it:
    // it does not exist while the menu is still loading.
    final list = find.descendant(
      of: find.byType(MerchantMenuScreen),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axis == Axis.vertical,
      ),
    );
    await pumpUntilFound(tester, list);
    await tester.scrollUntilVisible(
      _row(_seededHiddenFood),
      200,
      scrollable: list.first,
    );
    expect(
      _inRow(_seededHiddenFood, find.text('Hidden by admin')),
      findsOneWidget,
    );
  });
}
