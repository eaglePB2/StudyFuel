import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';
import 'package:studyfuel/features/merchant_sales/widgets/busiest_hours.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_skeleton.dart';

import '../../support/browse_harness.dart';
import '../../support/partner_sales_harness.dart';

/// Tall enough to build every section without scrolling.
const _tall = Size(400, 2600);

IconButton _export(WidgetTester t) => t.widget<IconButton>(
  find.descendant(of: find.byType(AppBar), matching: find.byType(IconButton)),
);

Finder _segment(String label) => find.descendant(
  of: find.byType(SfRangeControl),
  matching: find.text(label),
);

Future<void> _selectRange(WidgetTester t, String label) async {
  await t.tap(_segment(label));
  await settle(t);
}

void main() {
  group('data', () {
    testWidgets('Sales shows tiles, chart, top foods, rating and reviews', (
      t,
    ) async {
      await pumpSales(t, FakeSalesRepo(), size: _tall);
      expect(find.text('Sales'), findsOneWidget);
      for (final label in [
        'Revenue',
        'Orders',
        'Average order',
        'Items sold',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('RM 1,845.00'), findsOneWidget);
      expect(find.text('214'), findsOneWidget);
      expect(find.text('RM 8.62'), findsOneWidget);
      expect(find.text('301'), findsOneWidget);
      expect(find.byType(SfBarChart), findsOneWidget);
      expect(find.text('Top foods'), findsOneWidget);
      expect(find.text('Nasi Lemak Ayam'), findsNWidgets(2)); // food + review
      expect(find.text('88 sold'), findsOneWidget);
      expect(find.text('RM 748.00'), findsOneWidget);
      expect(find.text('4.4 · 12 ratings'), findsOneWidget);
      expect(find.text('All time 4.3 (140)'), findsOneWidget);
      expect(find.text('Recent reviews'), findsOneWidget);
      expect(find.text('Sambal was great'), findsOneWidget);
      expect(find.text('Aina R. · 1 hour ago'), findsOneWidget);
      expect(find.text('See all reviews'), findsOneWidget);
    });

    testWidgets('a deleted food says so in text', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          topFoods: [
            {
              'food_id': 9,
              'name': 'Old Soup',
              'quantity': 3,
              'revenue_sen': 900,
              'is_deleted': true,
            },
          ],
        );
      await pumpSales(t, repo, size: _tall);
      expect(find.text('Old Soup'), findsOneWidget);
      expect(find.text('Removed from menu'), findsOneWidget);
    });

    testWidgets('an average of null is a dash', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async =>
            salesDashboard(range: range, average: (null, null));
      await pumpSales(t, repo, size: _tall);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('each delta case: up, down, New, No change', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          revenue: (112, 100),
          orders: (80, 100),
          items: (5, 0),
          average: (862, 862),
        );
      await pumpSales(t, repo, size: _tall);
      expect(find.text('+12% vs yesterday'), findsOneWidget);
      expect(find.text('-20% vs yesterday'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('No change'), findsOneWidget);
      // Revenue and the rating are up.
      expect(find.byIcon(Icons.arrow_upward), findsNWidgets(2));
      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
    });
  });

  group('ranges', () {
    testWidgets('Today: hourly chart, no busiest hours, vs yesterday', (
      t,
    ) async {
      await pumpSales(t, FakeSalesRepo(), size: _tall);
      expect(find.text('Revenue by hour'), findsOneWidget);
      expect(find.byType(BusiestHours), findsNothing);
      expect(find.text('+14% vs yesterday'), findsWidgets);
      expect(find.text('+0.3 vs yesterday'), findsOneWidget);
    });

    testWidgets('7 days: daily chart, busiest hours, vs previous 7 days', (
      t,
    ) async {
      await pumpSales(t, FakeSalesRepo(), size: _tall);
      await _selectRange(t, '7 days');
      expect(find.text('Revenue by day'), findsOneWidget);
      expect(find.text('Busiest 12:00–13:00'), findsOneWidget);
      expect(find.text('+14% vs previous 7 days'), findsWidgets);
      expect(find.text('+0.3 vs previous 7 days'), findsOneWidget);
    });

    testWidgets('30 days: vs previous 30 days', (t) async {
      await pumpSales(t, FakeSalesRepo(), size: _tall);
      await _selectRange(t, '30 days');
      expect(find.byType(BusiestHours), findsOneWidget);
      expect(find.text('+14% vs previous 30 days'), findsWidgets);
    });

    testWidgets('busiest hours hide when every hour is zero', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async =>
            salesDashboard(range: range, byHour: List.filled(24, 0));
      await pumpSales(t, repo, size: _tall);
      await _selectRange(t, '7 days');
      expect(find.text('Revenue by day'), findsOneWidget);
      expect(find.textContaining('Busiest'), findsNothing);
    });

    testWidgets('the choice is kept for the session, not on disk', (t) async {
      final repo = FakeSalesRepo();
      final c = await pumpSales(t, repo, size: _tall);
      await _selectRange(t, '30 days');
      expect(c.read(salesRangeProvider), SalesRange.month);
      // Leave the screen and come back with the same session.
      await t.pumpWidget(const SizedBox());
      await pumpSales(t, repo, container: c, size: _tall);
      expect(
        t
            .widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>))
            .selected,
        {SalesRange.month.index},
      );
      expect(repo.dashboardCalls.last, SalesRange.month);
    });
  });

  group('refresh', () {
    testWidgets('fetches on open and on every range change, nothing more', (
      t,
    ) async {
      final repo = FakeSalesRepo();
      await pumpSales(t, repo, size: _tall);
      expect(repo.dashboardCalls, [SalesRange.today]);
      await _selectRange(t, '7 days');
      expect(repo.dashboardCalls, [SalesRange.today, SalesRange.week]);
      await _selectRange(t, 'Today');
      expect(repo.dashboardCalls, [
        SalesRange.today,
        SalesRange.week,
        SalesRange.today,
      ]);
    });

    testWidgets('no polling: time passing fetches nothing', (t) async {
      final repo = FakeSalesRepo();
      await pumpSales(t, repo, size: _tall);
      await t.pump(const Duration(minutes: 30));
      expect(repo.dashboardCalls, hasLength(1));
    });

    testWidgets('pull to refresh fetches the same range again', (t) async {
      final repo = FakeSalesRepo();
      await pumpSales(t, repo);
      await t.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(repo.dashboardCalls, [SalesRange.today, SalesRange.today]);
    });

    testWidgets('a failed refresh keeps the numbers and says so', (t) async {
      final repo = FakeSalesRepo();
      await pumpSales(t, repo);
      repo.onDashboard = (_) async => throw const ApiNetworkException();
      await t.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('RM 1,845.00'), findsOneWidget);
      expect(find.textContaining('Could not refresh'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('loading shows the skeleton, then the data', (t) async {
      final gate = Completer<void>();
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async {
          await gate.future;
          return salesDashboard(range: range);
        };
      await pumpSales(t, repo);
      expect(find.byType(SalesSkeleton), findsOneWidget);
      expect(find.byType(SfRangeControl), findsOneWidget);
      gate.complete();
      await settle(t);
      expect(find.byType(SalesSkeleton), findsNothing);
      expect(find.text('Revenue'), findsOneWidget);
    });

    testWidgets('a range change shows the skeleton while it loads', (t) async {
      final gate = Completer<void>();
      final repo = FakeSalesRepo();
      await pumpSales(t, repo);
      repo.onDashboard = (range) async {
        await gate.future;
        return salesDashboard(range: range);
      };
      await _selectRange(t, '7 days');
      expect(find.byType(SalesSkeleton), findsOneWidget);
      gate.complete();
      await settle(t);
      expect(find.byType(SalesSkeleton), findsNothing);
    });

    testWidgets('offline shows the message and Try again recovers', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (_) async => throw const ApiNetworkException();
      await pumpSales(t, repo);
      expect(find.byType(SfErrorState), findsOneWidget);
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byType(SfRangeControl), findsOneWidget);
      repo.onDashboard = (range) async => salesDashboard(range: range);
      await t.tap(find.text('Try again'));
      await settle(t);
      expect(find.byType(SfErrorState), findsNothing);
      expect(find.text('Revenue'), findsOneWidget);
      expect(repo.dashboardCalls, hasLength(2));
    });

    testWidgets('a server error uses the shared copy', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (_) async => throw const ApiServerException(500);
      await pumpSales(t, repo);
      expect(
        find.text(
          'Something went wrong on our side. Please try again shortly.',
        ),
        findsOneWidget,
      );
    });

    for (final range in SalesRange.values) {
      testWidgets('empty ${range.label}: calm message, no zero tiles', (
        t,
      ) async {
        final repo = FakeSalesRepo()
          ..onDashboard = (r) async => emptyDashboard(r);
        final c = await pumpSales(t, repo, size: _tall);
        if (range != SalesRange.today) await _selectRange(t, range.label);
        expect(c.read(salesRangeProvider), range);
        expect(find.text(range.emptyTitle), findsOneWidget);
        expect(find.byType(SfStatTile), findsNothing);
        expect(find.byType(SfBarChart), findsNothing);
        expect(find.byType(SfRangeControl), findsOneWidget);
        expect(find.text('Rating'), findsNothing);
        expect(find.text('Recent reviews'), findsNothing);
      });
    }

    testWidgets('empty copy per range', (t) async {
      expect(SalesRange.today.emptyTitle, 'No sales yet today');
      expect(SalesRange.week.emptyTitle, 'No sales in the last 7 days');
      expect(SalesRange.month.emptyTitle, 'No sales in the last 30 days');
    });

    testWidgets('no sales, but ratings and reviews still show', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          revenue: (0, 0),
          orders: (0, 0),
          items: (0, 0),
          average: (null, null),
          topFoods: [],
        );
      await pumpSales(t, repo, size: _tall);
      expect(find.text('No sales yet today'), findsOneWidget);
      expect(find.byType(SfStatTile), findsNothing);
      expect(find.text('4.4 · 12 ratings'), findsOneWidget);
      expect(find.text('Recent reviews'), findsOneWidget);
    });
  });

  group('rating card', () {
    Map<String, dynamic> rating({
      double? avg = 4.4,
      int count = 12,
      double? prev = 4.1,
      int prevCount = 9,
    }) => {
      'range': {
        'average': avg,
        'count': count,
        'previous_average': prev,
        'previous_count': prevCount,
      },
      'all_time': {'average': 4.3, 'count': 140},
    };

    testWidgets('no earlier ratings: no comparison line', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          rating: rating(prev: null, prevCount: 0),
        );
      await pumpSales(t, repo, size: _tall);
      expect(find.text('4.4 · 12 ratings'), findsOneWidget);
      expect(find.textContaining('+0.3'), findsNothing);
    });

    testWidgets('no ratings in the range', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          rating: rating(avg: null, count: 0, prev: 4.1),
        );
      await pumpSales(t, repo, size: _tall);
      expect(find.text('No ratings in this period'), findsOneWidget);
      expect(find.text('All time 4.3 (140)'), findsOneWidget);
    });
  });

  group('reviews', () {
    testWidgets('no reviews: no section and no button', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async =>
            salesDashboard(range: range, reviews: []);
      await pumpSales(t, repo, size: _tall);
      expect(find.text('Recent reviews'), findsNothing);
      expect(find.text('See all reviews'), findsNothing);
    });

    testWidgets('a review without a comment says "No comment"', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async =>
            salesDashboard(range: range, reviews: [reviewJson(comment: null)]);
      await pumpSales(t, repo, size: _tall);
      expect(find.text('No comment'), findsOneWidget);
    });

    testWidgets('See all reviews opens the reviews screen', (t) async {
      final repo = FakeSalesRepo();
      await pumpSales(t, repo, size: _tall);
      await t.tap(find.text('See all reviews'));
      await settle(t);
      expect(find.text('Reviews'), findsOneWidget);
      expect(repo.reviewCalls, [1]);
    });
  });

  group('export', () {
    Finder action() => find.byTooltip('Export CSV');

    testWidgets('shares the selected range as a file', (t) async {
      final repo = FakeSalesRepo();
      final sharer = FakeCsvSharer();
      await pumpSales(t, repo, sharer: sharer);
      await _selectRange(t, '30 days');
      await t.tap(action());
      await settle(t);
      expect(repo.exportCalls, [SalesRange.month]);
      expect(
        sharer.shared.single.filename,
        'studyfuel-sales-30d-2026-12-03.csv',
      );
      expect(sharer.shared.single.bytes.take(3), [0xEF, 0xBB, 0xBF]);
      expect(find.byType(SnackBar), findsNothing);
      expect(_export(t).onPressed, isNotNull);
    });

    testWidgets('the action is 48dp with a tooltip', (t) async {
      await pumpSales(t, FakeSalesRepo());
      final size = t.getSize(action());
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('busy: disabled with a spinner, a second tap does nothing', (
      t,
    ) async {
      final gate = Completer<void>();
      final repo = FakeSalesRepo();
      final sharer = FakeCsvSharer()..gate = gate.future;
      await pumpSales(t, repo, sharer: sharer);
      await t.tap(action());
      await t.pump();
      await t.pump();
      expect(find.byTooltip('Exporting CSV'), findsOneWidget);
      expect(_export(t).onPressed, isNull);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await t.tap(find.byTooltip('Exporting CSV'), warnIfMissed: false);
      await t.pump();
      expect(repo.exportCalls, hasLength(1));
      gate.complete();
      await settle(t);
      expect(sharer.shared, hasLength(1));
      expect(_export(t).onPressed, isNotNull);
    });

    testWidgets('too many exports: plain message, button back', (t) async {
      final repo = FakeSalesRepo()
        ..onExport = (_) async => throw const ApiThrottledException();
      await pumpSales(t, repo);
      await t.tap(action());
      await settle(t);
      expect(
        find.text('Too many exports. Try again in a minute.'),
        findsOneWidget,
      );
      expect(_export(t).onPressed, isNotNull);
    });

    testWidgets('offline: the offline message', (t) async {
      final repo = FakeSalesRepo()
        ..onExport = (_) async => throw const ApiNetworkException();
      await pumpSales(t, repo);
      await t.tap(action());
      await settle(t);
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(_export(t).onPressed, isNotNull);
    });

    testWidgets('a share-sheet failure is a snackbar too', (t) async {
      final sharer = FakeCsvSharer()..failWith = StateError('no share');
      await pumpSales(t, FakeSalesRepo(), sharer: sharer);
      await t.tap(action());
      await settle(t);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(_export(t).onPressed, isNotNull);
    });
  });

  group('layout', () {
    for (final range in SalesRange.values) {
      testWidgets('${range.label} fits 360x800 at 1.3x text', (t) async {
        await pumpSales(t, FakeSalesRepo(), textScale: 1.3);
        if (range != SalesRange.today) await _selectRange(t, range.label);
        // Scroll through everything: lazy rows build as they come in.
        for (var i = 0; i < 6; i++) {
          await t.drag(find.byType(ListView).first, const Offset(0, -500));
          await t.pump();
        }
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('long numbers fit 360x800 at 1.3x text', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (range) async => salesDashboard(
          range: range,
          revenue: (123456789, 100000000),
          orders: (99999, 88888),
          items: (999999, 888888),
          average: (123456, 100000),
        );
      await pumpSales(t, repo, textScale: 1.3);
      expect(t.takeException(), isNull);
      expect(find.text('RM 1,234,567.89'), findsOneWidget);
    });

    testWidgets('empty state fits 360x800 at 1.3x text', (t) async {
      final repo = FakeSalesRepo()
        ..onDashboard = (r) async => emptyDashboard(r);
      await pumpSales(t, repo, textScale: 1.3);
      expect(t.takeException(), isNull);
    });

    testWidgets('a tablet width is capped like the other lists', (t) async {
      await pumpSales(t, FakeSalesRepo(), size: const Size(1000, 1400));
      expect(t.takeException(), isNull);
      expect(t.getSize(find.byType(SfStatTile).first).width, lessThan(600 / 2));
    });
  });
}
