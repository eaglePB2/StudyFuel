// Needs the PF-P4 partner dashboard endpoints
// (docs/api/partner-dashboard-v1.md), the seeded merchant@studyfuel.test
// account and the Kopi Corner demo sales (the seeder builds them relative to
// today, so tools/integration/run.mjs reseeds before every pass):
//   php artisan db:seed --class=PartnerSalesDemoSeeder
// Read-only: nothing is changed on the server. The CSV share sheet is system
// UI that the test cannot drive, so the export step only checks that no error
// shows and that the action is either back to enabled or still busy behind
// the sheet.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/app.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/merchant_sales/merchant_sales_screen.dart';
import 'package:studyfuel/features/merchant_sales/partner_reviews_screen.dart';
import 'package:studyfuel/features/merchant_shell/merchant_shell.dart';

import 'support/helpers.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _range(String label) => find.descendant(
  of: find.byType(SfRangeControl),
  matching: find.text(label),
);

Finder _salesScrollable() => find.descendant(
  of: find.byType(MerchantSalesScreen),
  matching: find.byType(Scrollable),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PF-P4 Sales: ranges, reviews list and CSV export', (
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

    // Sales tab, between Menu and Store. Opens on Today: either the numbers
    // or the calm "no sales yet" message; never the hours strip.
    await tapOn(tester, _tab('Sales'));
    await pumpUntilFound(tester, find.byType(SfRangeControl));
    await pumpUntilFound(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is SfStatTile ||
            (w is SfEmptyState && w.title == 'No sales yet today'),
      ),
    );
    expect(find.textContaining('Busiest'), findsNothing);

    // 7 days: comparison copy and the busiest-hours strip.
    await tapOn(tester, _range('7 days'));
    await pumpUntilFound(tester, find.text('Revenue'));
    expect(find.textContaining('vs previous 7 days'), findsWidgets);
    await pumpUntilFound(tester, find.textContaining('Busiest'));
    expect(find.text('Revenue by day'), findsOneWidget);

    // 30 days.
    await tapOn(tester, _range('30 days'));
    await pumpUntilFound(tester, find.textContaining('vs previous 30 days'));
    expect(find.textContaining('Busiest'), findsOneWidget);

    // Recent reviews, then the full list.
    await tester.scrollUntilVisible(
      find.text('See all reviews'),
      300,
      scrollable: _salesScrollable().first,
    );
    await tapOn(tester, find.text('See all reviews'));
    await pumpUntilFound(tester, find.byType(SfReviewTile));
    expect(find.text('Reviews'), findsOneWidget);
    await tester.drag(
      find.descendant(
        of: find.byType(PartnerReviewsScreen),
        matching: find.byType(Scrollable),
      ).first,
      const Offset(0, -600),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SfErrorState), findsNothing);
    await tapOn(tester, find.byType(BackButton));
    await pumpUntilFound(tester, find.byType(SfRangeControl));

    // The range survived the round trip.
    expect(
      tester
          .widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>))
          .selected,
      {2},
    );

    // Export: the system share sheet opens over the app. No error may show.
    await tapOn(tester, find.byTooltip('Export CSV'));
    await pumpUntilFound(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is IconButton &&
            (w.tooltip == 'Export CSV' || w.tooltip == 'Exporting CSV'),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.textContaining('Too many exports'), findsNothing);
  });
}
