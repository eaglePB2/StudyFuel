import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_delta.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/sales_chart_data.dart';

import '../../support/partner_sales_harness.dart';

void main() {
  group('parsing (contract samples)', () {
    test('dashboard', () {
      final d = SalesDashboard.fromJson(dashboardJson());
      expect(d.revenue.current, 184500);
      expect(d.revenue.previous, 162000);
      expect(d.orders.now, 214);
      expect(d.itemsSold.now, 301);
      expect(d.averageOrder.current, 862);
      expect(d.points, hasLength(7));
      expect(d.byHour, hasLength(24));
      expect(d.byHour[12], 61);
      expect(d.topFoods.single.name, 'Nasi Lemak Ayam');
      expect(d.topFoods.single.quantity, 88);
      expect(d.topFoods.single.revenueSen, 74800);
      expect(d.topFoods.single.isDeleted, isFalse);
      expect(d.rating.average, 4.4);
      expect(d.rating.previousCount, 9);
      expect(d.allTime.average, 4.3);
      expect(d.allTime.count, 140);
      expect(d.recentReviews.single.reviewer, 'Aina R.');
      expect(d.hasSales, isTrue);
    });

    test('nulls: average with no orders, ratings with count 0', () {
      final d = emptyDashboard(SalesRange.today);
      expect(d.averageOrder.current, isNull);
      expect(d.rating.average, isNull);
      expect(d.allTime.average, isNull);
      expect(d.hasSales, isFalse);
    });

    test('review: comment may be null or blank', () {
      final r = PartnerReview.fromJson(reviewJson(comment: null));
      expect(r.comment, isNull);
      expect(PartnerReview.fromJson(reviewJson(comment: ' ')).comment, isNull);
      final full = PartnerReview.fromJson(reviewJson());
      expect(full.comment, 'Sambal was great');
      expect(full.foodName, 'Nasi Lemak Ayam');
      expect(full.stars, 5);
      expect(full.updatedAt, DateTime.utc(2026, 12, 3, 4, 40));
    });

    test('a wrong shape throws FormatException', () {
      expect(
        () => SalesDashboard.fromJson({
          ...dashboardJson(),
          'by_hour': [1],
        }),
        throwsFormatException,
      );
      expect(() => SalesDashboard.fromJson('x'), throwsFormatException);
    });
  });

  group('wallClock', () {
    test('keeps the hour and day as written, whatever the offset', () {
      final t = wallClock('2026-11-27T00:00:00+08:00');
      expect((t.year, t.month, t.day, t.hour), (2026, 11, 27, 0));
      // The naive way shifts both: this is what the test guards against.
      final naive = DateTime.parse('2026-11-27T00:00:00+08:00');
      expect(naive.toUtc().day, 26);
      expect(wallClock('2026-12-03T23:00:00+08:00').hour, 23);
      expect(wallClock('2026-12-03T23:00:00-05:00').hour, 23);
    });

    test('a bad value throws', () {
      expect(() => wallClock('soon'), throwsFormatException);
    });
  });

  group('SalesDelta', () {
    // (current, previous, kind, percent, text vs yesterday)
    final table = <(int, int, SalesDeltaKind, int, String)>[
      (112, 100, SalesDeltaKind.up, 12, '+12% vs yesterday'),
      (92, 100, SalesDeltaKind.down, 8, '-8% vs yesterday'),
      (5, 0, SalesDeltaKind.fresh, 0, 'New'),
      (0, 0, SalesDeltaKind.flat, 0, 'No change'),
      (7, 7, SalesDeltaKind.flat, 0, 'No change'),
      (0, 10, SalesDeltaKind.down, 100, '-100% vs yesterday'),
      (300, 100, SalesDeltaKind.up, 200, '+200% vs yesterday'),
      // Half rounds up (away from zero): 12.5% -> 13, 2.5% -> 3.
      (225, 200, SalesDeltaKind.up, 13, '+13% vs yesterday'),
      (195, 200, SalesDeltaKind.down, 3, '-3% vs yesterday'),
      // Rounds down below half: 12.4% -> 12.
      (1124, 1000, SalesDeltaKind.up, 12, '+12% vs yesterday'),
      // A change that rounds to 0% is no change.
      (10004, 10000, SalesDeltaKind.flat, 0, 'No change'),
    ];
    for (final (cur, prev, kind, pct, text) in table) {
      test('$cur vs $prev -> $text', () {
        final d = SalesDelta.of(cur, prev);
        expect(d.kind, kind);
        expect(d.percent, pct);
        expect(d.text('yesterday'), text);
      });
    }

    test('the comparison is named per range', () {
      expect(
        SalesDelta.of(11, 10).text(SalesRange.week.previousLabel),
        '+10% vs previous 7 days',
      );
      expect(
        SalesDelta.of(9, 10).text(SalesRange.month.previousLabel),
        '-10% vs previous 30 days',
      );
      expect(SalesRange.today.previousLabel, 'yesterday');
    });

    test('average: no value, no delta; no previous is New', () {
      expect(nullableDelta(null, 100), isNull);
      expect(nullableDelta(null, null), isNull);
      expect(nullableDelta(100, null)!.kind, SalesDeltaKind.fresh);
      expect(nullableDelta(110, 100)!.percent, 10);
    });

    test('large amounts do not overflow or lose precision', () {
      final d = SalesDelta.of(9000000000, 8000000000);
      expect(d.percent, 13);
    });
  });

  group('ratingDelta', () {
    test('compares in tenths', () {
      final up = ratingDelta(4.4, 4.1, 'previous 7 days')!;
      expect(up.kind, SalesDeltaKind.up);
      expect(up.text, '+0.3 vs previous 7 days');
      final down = ratingDelta(4.1, 4.4, 'yesterday')!;
      expect(down.kind, SalesDeltaKind.down);
      expect(down.text, '-0.3 vs yesterday');
      expect(ratingDelta(4.4, 4.4, 'x')!.text, 'No change');
      expect(ratingDelta(5, 3.5, 'x')!.text, '+1.5 vs x');
    });

    test('nothing without both averages', () {
      expect(ratingDelta(null, 4, 'x'), isNull);
      expect(ratingDelta(4, null, 'x'), isNull);
    });
  });

  group('money', () {
    test('grouped RM with two decimals from sen', () {
      expect(SfPrice.format(184500, grouped: true), 'RM 1,845.00');
      expect(SfPrice.format(0, grouped: true), 'RM 0.00');
      expect(SfPrice.format(5, grouped: true), 'RM 0.05');
      expect(SfPrice.format(99999, grouped: true), 'RM 999.99');
      expect(SfPrice.format(100000, grouped: true), 'RM 1,000.00');
      expect(SfPrice.format(123456789, grouped: true), 'RM 1,234,567.89');
      expect(SfPrice.format(-184505, grouped: true), '-RM 1,845.05');
      // Unchanged for the rest of the app.
      expect(SfPrice.format(100000), 'RM 1000.00');
    });
  });

  group('chart', () {
    test('Today: 24 hourly bars, a label every 3 hours', () {
      final points = SalesDashboard.fromJson(
        dashboardJson(range: SalesRange.today),
      ).points;
      final c = salesChart(points, SalesRange.today);
      expect(c.bars, hasLength(24));
      expect([for (final b in c.bars) b.label].whereType<String>().toList(), [
        '00',
        '03',
        '06',
        '09',
        '12',
        '15',
        '18',
        '21',
      ]);
      expect(c.bars[12].tooltip, '12:00–13:00\nRM 120.00 · 3 orders');
      expect(c.bars[23].tooltip.split('\n').first, '23:00–00:00');
      expect(c.bars[0].tooltip, endsWith('0 orders'));
    });

    test('7 days: weekday names; 30 days: every 5th day number', () {
      final week = salesChart(
        SalesDashboard.fromJson(dashboardJson()).points,
        SalesRange.week,
      );
      // 2026-11-27 is a Friday.
      expect(
        [for (final b in week.bars) b.label],
        [
          'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', //
        ],
      );
      expect(week.bars.last.tooltip, startsWith('Thu 3 Dec\n'));
      final month = salesChart(
        SalesDashboard.fromJson(dashboardJson(range: SalesRange.month)).points,
        SalesRange.month,
      );
      expect(month.bars, hasLength(30));
      // 30 days ending 3 Dec start on 4 Nov.
      expect([for (final b in month.bars) b.label].whereType<String>(), [
        '4', '9', '14', '19', '24', '29', //
      ]);
    });

    test('summary: total, orders and the best bar (earliest on a tie)', () {
      final points = SalesDashboard.fromJson(
        dashboardJson(
          range: SalesRange.today,
          pointRevenue: (i) => i == 8 || i == 12 ? 50000 : (i == 9 ? 100 : 0),
        ),
      ).points;
      final c = salesChart(points, SalesRange.today);
      expect(
        c.summary,
        'Revenue RM 1,001.00 from 9 orders. '
        'Best hour 08:00–09:00, RM 500.00.',
      );
    });

    test('summary without sales has no best bar', () {
      final points = SalesDashboard.fromJson(
        dashboardJson(pointRevenue: (_) => 0),
      ).points;
      expect(
        salesChart(points, SalesRange.week).summary,
        'Revenue RM 0.00 from 0 orders.',
      );
    });

    test('busiestHour: top count, earliest on a tie, null when all zero', () {
      expect(busiestHour(salesDashboard().byHour), 12);
      expect(busiestHour([0, 5, 0, 5, ...List.filled(20, 0)]), 1);
      expect(busiestHour(List.filled(24, 0)), isNull);
      expect(hourRange(12), '12:00–13:00');
      expect(hourRange(23), '23:00–00:00');
    });
  });

  group('exportFilename', () {
    const fallback = 'studyfuel-sales-7d.csv';
    test('takes the header name', () {
      expect(
        exportFilename(
          'attachment; filename="studyfuel-sales-7d-2026-12-03.csv"',
          fallback,
        ),
        'studyfuel-sales-7d-2026-12-03.csv',
      );
    });

    test('falls back when missing or empty', () {
      expect(exportFilename(null, fallback), fallback);
      expect(exportFilename('attachment', fallback), fallback);
      expect(exportFilename('attachment; filename=".."', fallback), fallback);
    });

    test('cannot leave the temp directory', () {
      final name = exportFilename(
        'attachment; filename="../../etc/passwd"',
        fallback,
      );
      expect(name, isNot(contains('/')));
      expect(name, isNot(contains(r'\')));
    });
  });
}
