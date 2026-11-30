import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/core/router/routes.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart';
import '../../support/browse_fixtures.dart';

GatedAdapter _app() => gatedRoutes({
  meRoute: (_) => jsonResponse(200, {'user': userJson(verified: true)}),
  ...browseRoutes(),
});

void main() {
  testWidgets('Home -> partner -> food -> Back -> Back -> Home', (t) async {
    final c = await pumpAuthApp(t, _app(), token: 'tok');
    expect(locationOf(c), Routes.studentMenu);
    expect(find.text('Our partners'), findsOneWidget);
    // The bottom nav belongs to the shell and is covered by pushed pages.
    expect(find.byType(NavigationBar), findsOneWidget);

    await t.tap(find.byType(SfMerchantCard).first);
    await t.pumpAndSettle();
    expect(locationOf(c), '/merchants/3');
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Coffee and toast'), findsOneWidget);

    await scrollUntil(t, find.text('Nasi Lemak 41'));
    await t.tap(find.text('Nasi Lemak 41'));
    await t.pumpAndSettle();
    expect(locationOf(c), '/foods/41');
    expect(find.text('Spicy'), findsOneWidget);

    // System Back (predictive Back) walks the stack one page at a time.
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(locationOf(c), '/merchants/3');
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(locationOf(c), Routes.studentMenu);
    expect(find.text('Our partners'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('app bar Back arrow also returns', (t) async {
    final c = await pumpAuthApp(t, _app(), token: 'tok');
    await t.tap(find.byType(SfFoodCard).first);
    await t.pumpAndSettle();
    expect(locationOf(c), '/foods/41');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(locationOf(c), Routes.studentMenu);
  });

  testWidgets('search from Home, then Back', (t) async {
    final c = await pumpAuthApp(t, _app(), token: 'tok');
    await t.tap(find.byType(SfSearchBar));
    await t.pumpAndSettle();
    expect(locationOf(c), Routes.search);
    expect(find.text('Popular tags'), findsOneWidget);
    expect(find.byType(SfFoodCard), findsNWidgets(2));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(locationOf(c), Routes.studentMenu);
  });

  testWidgets('a deep link has Back to the menu instead of nothing', (t) async {
    final c = await pumpAuthApp(t, _app(), token: 'tok');
    c.read(routerProvider).go('/foods/41');
    await t.pumpAndSettle();
    expect(locationOf(c), '/foods/41');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(locationOf(c), Routes.studentMenu);
  });

  testWidgets('works end to end at 2.0x text', (t) async {
    final c = await pumpAuthApp(t, _app(), token: 'tok', textScale: 2.0);
    expect(t.takeException(), isNull);
    await t.tap(find.byType(SfMerchantCard).first);
    await t.pumpAndSettle();
    expect(locationOf(c), '/merchants/3');
    expect(t.takeException(), isNull);
  });
}

Future<void> scrollUntil(WidgetTester t, Finder f) =>
    t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
