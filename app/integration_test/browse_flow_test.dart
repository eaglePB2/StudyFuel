import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable, TextField;
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_back_button.dart';
import 'package:studyfuel/features/browse/food_details_body.dart';
import 'package:studyfuel/features/browse/home_popular_foods_section.dart';
import 'package:studyfuel/features/browse/home_screen.dart';
import 'package:studyfuel/features/browse/merchant_details_body.dart';
import 'package:studyfuel/features/browse/search_screen.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';
import 'package:studyfuel/main.dart' as app;

import 'support/helpers.dart';

Finder _merchantCard(String name) =>
    find.byWidgetPredicate((w) => w is SfMerchantCard && w.name == name);

Finder _foodCard(String name) =>
    find.byWidgetPredicate((w) => w is SfFoodCard && w.name == name);

/// Taps the app bar back button of the topmost route.
Future<void> _back(WidgetTester tester) async {
  await tapOn(tester, find.byType(BrowseBackButton).last);
}

/// Plain wait for [finder]; 30 s default covers the first cold request.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) => pumpUntilFound(tester, finder, timeout: timeout);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SF-P3 browse flow against the real backend', (tester) async {
    await const SecureTokenStore().clear();

    await app.main();
    await waitFor(tester, find.text('Welcome back'));
    await registerFreshStudent(tester);
    await waitFor(tester, find.byType(StudentShell));

    // 1. Home: partners and popular foods.
    await waitFor(tester, _merchantCard('Kopi Corner (demo)'));
    for (final n in [
      'Kopi Corner (demo)',
      'Mamak Express (demo)',
      'Rice Bowl Station (demo)',
      'Midnight Bites (demo)',
    ]) {
      expect(_merchantCard(n), findsOneWidget, reason: n);
    }
    expect(find.text('Closed Kitchen (demo)'), findsNothing);
    expect(
      find.descendant(
        of: _merchantCard('Midnight Bites (demo)'),
        matching: find.text('Open'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _merchantCard('Mamak Express (demo)'),
        matching: find.text('Closed'),
      ),
      findsOneWidget,
    );
    await waitFor(
      tester,
      find.descendant(
        of: find.byType(HomePopularFoodsSection),
        matching: find.byType(SfFoodCard),
      ),
    );

    // 2. Merchant details: Kopi Corner.
    await tapOn(tester, _merchantCard('Kopi Corner (demo)'));
    await waitFor(tester, find.byType(MerchantDetailsBody));
    final merchantScroll = find.descendant(
      of: find.byType(MerchantDetailsBody),
      matching: find.byType(Scrollable),
    );
    expect(
      find.text('Coffee and light breakfast near the library.'),
      findsOneWidget,
    );
    expect(find.text('Opening hours'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Demo block, ground floor'),
      200,
      scrollable: merchantScroll.first,
    );
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('Demo block, ground floor'), findsOneWidget);
    await waitFor(tester, _foodCard('Kopi O'));
    await tester.scrollUntilVisible(
      _foodCard('Butter Croissant'),
      200,
      scrollable: merchantScroll.first,
    );
    expect(
      find.descendant(
        of: _foodCard('Butter Croissant'),
        matching: find.text('Sold out'),
      ),
      findsOneWidget,
    );
    expect(find.text('Retired Curry Puff'), findsNothing);

    // 3. Food details: Kopi O.
    await tester.scrollUntilVisible(
      _foodCard('Kopi O'),
      -200,
      scrollable: merchantScroll.first,
    );
    await tapOn(tester, _foodCard('Kopi O'));
    await waitFor(tester, find.byType(FoodDetailsBody));
    final body = find.byType(FoodDetailsBody);
    expect(
      find.descendant(of: body, matching: find.text('Kopi O')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: body, matching: find.text('RM 3.50')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: body, matching: find.text('Kopi Corner (demo)')),
      findsOneWidget,
    );
    await _back(tester);
    await pumpUntilGone(tester, find.byType(FoodDetailsBody));
    await _back(tester);
    await pumpUntilGone(tester, find.byType(MerchantDetailsBody));

    // 4. Search.
    await tester.scrollUntilVisible(
      find.byType(SfSearchBar),
      -300,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapOn(tester, find.byType(SfSearchBar));
    await waitFor(tester, find.byType(SearchScreen));
    final search = find.byType(SearchScreen);
    Finder inSearch(Finder f) => find.descendant(of: search, matching: f);
    await waitFor(tester, inSearch(find.byType(SfFoodCard)));

    final queryField = inSearch(find.byType(SfSearchBar));
    final searchScroll = inSearch(find.byType(Scrollable)).first;
    Future<void> setQuery(String text) async {
      await tester.scrollUntilVisible(
        queryField,
        -300,
        scrollable: searchScroll,
      );
      final field = find.descendant(
        of: queryField,
        matching: find.byType(TextField),
      );
      // Tap first so the field owns the (test) keyboard connection again.
      await tester.tap(field);
      await tester.pump();
      await tester.enterText(field, text);
      await tester.pump();
    }

    await setQuery('kopi');
    await tester.pump();
    // The query also matches the shop name, so all 5 active Kopi Corner foods.
    await waitFor(tester, inSearch(find.text('5 results')));
    for (final n in ['Kopi O', 'Kopi Latte']) {
      await tester.scrollUntilVisible(
        inSearch(_foodCard(n)),
        200,
        scrollable: searchScroll,
      );
    }
    expect(inSearch(find.text('Retired Curry Puff')), findsNothing);

    // Clear text, then filter by tag.
    await tester.scrollUntilVisible(queryField, -300, scrollable: searchScroll);
    await tapOn(tester, inSearch(find.byTooltip('Clear search')));
    await waitFor(tester, inSearch(find.text('Popular tags')));
    final noodles = find.descendant(
      of: search,
      matching: find.byWidgetPredicate(
        (w) => w is SfChip && w.label == 'noodles',
      ),
    );
    await waitFor(tester, noodles);
    await tapOn(tester, noodles);
    await waitFor(tester, inSearch(find.text('Mee Goreng Mamak')));
    expect(inSearch(find.text('Egg Fried Noodles')), findsOneWidget);
    expect(inSearch(find.text('Kopi O')), findsNothing);

    // Deselect tag, query a food of the inactive shop.
    await tapOn(tester, noodles);
    await setQuery('ghost');
    await tester.pump();
    await waitFor(tester, inSearch(find.text('No food found')));
    expect(inSearch(find.text('Ghost Curry')), findsNothing);
  });
}
