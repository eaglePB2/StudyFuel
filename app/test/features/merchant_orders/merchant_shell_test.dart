import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/app_router.dart';
import 'package:studyfuel/features/auth/user_role.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_menu_repository.dart';
import 'package:studyfuel/features/merchant_menu/merchant_menu_screen.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/merchant_orders_screen.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';
import 'package:studyfuel/features/merchant_orders/scanner/camera_access.dart';
import 'package:studyfuel/features/merchant_orders/scanner/scanner_view.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/merchant_sales_screen.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_skeleton.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';
import 'package:studyfuel/features/merchant_store/merchant_store_screen.dart';
import 'package:studyfuel/features/merchant_store/pause_card.dart';
import 'package:studyfuel/features/merchant_store/pause_chip.dart';

import '../../support/brand_finders.dart';
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/cart_support.dart';
import '../../support/fakes.dart';
import '../../support/partner_harness.dart';
import '../../support/partner_menu_harness.dart';
import '../../support/partner_sales_harness.dart';
import '../../support/partner_store_harness.dart';
import '../../support/session_overrides.dart';

Future<ProviderContainer> _pump(
  WidgetTester t, {
  Size size = portrait,
  FakePartnerRepo? repo,
  FakeSalesRepo? sales,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final container = ProviderContainer(
    overrides: [
      await emptyPrefsOverride(),
      signedInAs(UserRole.merchant),
      dioProvider.overrideWithValue(browseDio(browseAdapter())),
      healthRepositoryProvider.overrideWithValue(
        const FakeHealthRepository(HealthStatus.ok),
      ),
      partnerOrdersRepositoryProvider.overrideWithValue(
        repo ?? FakePartnerRepo(),
      ),
      partnerMenuRepositoryProvider.overrideWithValue(FakePartnerMenuRepo()),
      ...storeOverrides(FakePartnerStoreRepo()),
      partnerSalesRepositoryProvider.overrideWithValue(
        sales ?? FakeSalesRepo(),
      ),
      alertPlayerProvider.overrideWithValue(FakeAlertPlayer()),
      cameraAccessProvider.overrideWithValue(FakeCameraAccess()),
      scannerViewBuilderProvider.overrideWithValue(FakeCamera().builder),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const StudyfuelApp(),
    ),
  );
  await t.pumpAndSettle();
  return container;
}

String _location(ProviderContainer c) => c
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

void main() {
  testWidgets(
    'the partner header shows the PartnerFuel wordmark, not StudyFuel',
    (t) async {
      await _pump(t);
      expect(brandLogo(SfBrand.partnerfuel), findsOneWidget);
      expect(brandLogo(SfBrand.studyfuel), findsNothing);
      // The merchant shell runs on the partner theme; the test host's theme decides the variant.
      final logo = t.widget<SfBrandLogo>(brandLogo(SfBrand.partnerfuel));
      expect(
        (svgOf(t, SfBrand.partnerfuel).bytesLoader as SvgAssetLoader).assetName,
        logo.assetFor(
          Theme.of(t.element(brandLogo(SfBrand.partnerfuel))).brightness,
        ),
      );
    },
  );

  testWidgets('five tabs in order: Orders, Menu, Sales, Store, Profile', (
    t,
  ) async {
    final c = await _pump(t);
    expect(find.byType(MerchantShell), findsOneWidget);
    expect(find.byType(MerchantOrdersScreen), findsOneWidget);
    expect(_location(c), '/merchant/orders');
    const labels = ['Orders', 'Menu', 'Sales', 'Store', 'Profile'];
    for (final label in labels) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    final dests = t
        .widget<NavigationBar>(find.byType(NavigationBar))
        .destinations
        .cast<NavigationDestination>();
    expect([for (final d in dests) d.label], labels);
  });

  testWidgets('Sales tab shows the dashboard and keeps Store and Profile', (
    t,
  ) async {
    final c = await _pump(t);
    Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
    await t.tap(tab('Sales'));
    await t.pumpAndSettle();
    expect(find.byType(MerchantSalesScreen), findsOneWidget);
    expect(_location(c), '/merchant/sales');
    expect(find.text('Today'), findsOneWidget);

    await t.tap(tab('Store'));
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/store');
    await t.tap(tab('Profile'));
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/profile');
    // Back from any other tab goes to Orders, as before.
    await t.tap(tab('Sales'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/orders');
  });

  testWidgets('Sales refetches each time its tab is selected, no loader', (
    t,
  ) async {
    final repo = FakeSalesRepo();
    await _pump(t, sales: repo);
    Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
    await t.tap(tab('Sales'));
    await t.pumpAndSettle();
    expect(repo.dashboardCalls, hasLength(1));

    await t.tap(tab('Store'));
    await t.pumpAndSettle();
    final gate = Completer<SalesDashboard>();
    repo.onDashboard = (_) => gate.future;
    await t.tap(tab('Sales'));
    await t.pump();
    // Refetch is in flight; the old numbers stay, no skeleton.
    expect(repo.dashboardCalls, hasLength(2));
    expect(find.byType(SalesSkeleton), findsNothing);
    expect(find.text('RM 1,845.00'), findsOneWidget);

    gate.complete(salesDashboard(range: SalesRange.today));
    await t.pumpAndSettle();
    expect(find.byType(SalesSkeleton), findsNothing);
    expect(find.text('RM 1,845.00'), findsOneWidget);
  });

  testWidgets('Menu is the real screen; Profile is the shared screen', (
    t,
  ) async {
    final c = await _pump(t);
    Finder tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );
    await t.tap(tab('Menu'));
    await t.pumpAndSettle();
    expect(find.byType(MerchantMenuScreen), findsOneWidget);
    expect(_location(c), '/merchant/menu');

    await t.tap(tab('Profile'));
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/profile');
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('FAQ'), findsNothing);
  });

  testWidgets('Store tab shows the pause card; the Orders chip agrees', (
    t,
  ) async {
    final c = await _pump(t);
    expect(find.byType(PauseChip), findsOneWidget);
    expect(find.text('Taking orders'), findsOneWidget);
    await t.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Store'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(MerchantStoreScreen), findsOneWidget);
    expect(find.byType(PauseCard), findsOneWidget);
    expect(_location(c), '/merchant/store');
    // The chip is still alive (tabs are kept) and shows the same state.
    expect(find.text('Taking orders', skipOffstage: false), findsNWidgets(2));
  });

  testWidgets('Scan opens the scanner outside the shell; Back returns', (
    t,
  ) async {
    final c = await _pump(t);
    await t.tap(find.widgetWithText(SfButton, 'Scan'));
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/scan');
    expect(find.text('Scan pickup code'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(_location(c), '/merchant/orders');
  });

  testWidgets('no detail pane on a wide screen', (t) async {
    await _pump(t, size: const Size(1100, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(MerchantOrdersScreen), findsOneWidget);
    // The empty-detail placeholder of twoPane shells is not shown.
    expect(find.text('Select an order'), findsNothing);
  });
}
