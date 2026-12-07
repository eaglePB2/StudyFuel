import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_review.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/merchant_sales_screen.dart';
import 'package:studyfuel/features/merchant_sales/partner_reviews_screen.dart';
import 'package:studyfuel/features/merchant_sales/providers/csv_sharer.dart';

import 'browse_harness.dart';
import 'cart_support.dart';

/// PartnerReview JSON as in docs/api/partner-dashboard-v1.md.
Map<String, dynamic> reviewJson({
  int id = 77,
  int stars = 5,
  String? comment = 'Sambal was great',
  String food = 'Nasi Lemak Ayam',
  String? hiddenReason,
}) => {
  'id': id,
  'stars': stars,
  'comment': comment,
  'reviewer': 'Aina R.',
  'food_name': food,
  'updated_at': '2026-12-03T12:40:00+08:00',
  'hidden': hiddenReason == null ? null : {'reason': hiddenReason},
};

PartnerReview review({int id = 77, String? comment = 'Sambal was great'}) =>
    PartnerReview.fromJson(reviewJson(id: id, comment: comment));

/// The points of [range] as the server sends them: 24 hours, 7 or 30 days,
/// each with an offset. [revenue] picks a point's revenue in sen.
List<Map<String, dynamic>> pointsJson(
  SalesRange range, {
  int Function(int i)? revenue,
}) {
  final n = switch (range) {
    SalesRange.today => 24,
    SalesRange.week => 7,
    SalesRange.month => 30,
  };
  return [
    for (var i = 0; i < n; i++)
      {
        'start': range.isHourly
            ? '2026-12-03T${i.toString().padLeft(2, '0')}:00:00+08:00'
            : _day(DateTime(2026, 12, 3).subtract(Duration(days: n - 1 - i))),
        'orders': (revenue?.call(i) ?? 0) > 0 ? 3 : 0,
        'revenue_sen': revenue?.call(i) ?? 0,
      },
  ];
}

String _day(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}T00:00:00+08:00';

/// Dashboard JSON: the contract's 7d sample, with the series and the stat
/// pairs adjustable. No sales when [orders] is `(0, 0)`.
Map<String, dynamic> dashboardJson({
  SalesRange range = SalesRange.week,
  (int, int) revenue = (184500, 162000),
  (int, int) orders = (214, 190),
  (int, int) items = (301, 266),
  (int?, int?) average = (862, 853),
  int Function(int i)? pointRevenue,
  Map<String, dynamic>? rating,
  List<Map<String, dynamic>>? reviews,
  List<int>? byHour,
  List<Map<String, dynamic>>? topFoods,
}) {
  Map<String, int?> pair((int?, int?) p) => {'current': p.$1, 'previous': p.$2};
  return {
    'range': range.api,
    'window': {
      'from': '2026-11-27T00:00:00+08:00',
      'to': '2026-12-03T14:05:00+08:00',
    },
    'stats': {
      'revenue_sen': pair(revenue),
      'orders': pair(orders),
      'items_sold': pair(items),
      'average_order_sen': pair(average),
    },
    'series': {
      'unit': range.isHourly ? 'hour' : 'day',
      'points': pointsJson(range, revenue: pointRevenue ?? (i) => i * 1000),
    },
    'by_hour':
        byHour ??
        [
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          2,
          18,
          25,
          14,
          30,
          61,
          40,
          9,
          6,
          4,
          3,
          2,
          0,
          0,
          0,
          0,
          0,
        ],
    'top_foods':
        topFoods ??
        [
          {
            'food_id': 41,
            'name': 'Nasi Lemak Ayam',
            'quantity': 88,
            'revenue_sen': 74800,
            'is_deleted': false,
          },
        ],
    'rating':
        rating ??
        {
          'range': {
            'average': 4.4,
            'count': 12,
            'previous_average': 4.1,
            'previous_count': 9,
          },
          'all_time': {'average': 4.3, 'count': 140},
        },
    'recent_reviews': reviews ?? [reviewJson()],
  };
}

SalesDashboard salesDashboard({
  SalesRange range = SalesRange.week,
  (int, int) revenue = (184500, 162000),
  (int, int) orders = (214, 190),
  (int, int) items = (301, 266),
  (int?, int?) average = (862, 853),
  Map<String, dynamic>? rating,
  List<Map<String, dynamic>>? reviews,
  List<int>? byHour,
  List<Map<String, dynamic>>? topFoods,
}) => SalesDashboard.fromJson(
  dashboardJson(
    range: range,
    revenue: revenue,
    orders: orders,
    items: items,
    average: average,
    rating: rating,
    reviews: reviews,
    byHour: byHour,
    topFoods: topFoods,
  ),
);

SalesDashboard emptyDashboard(SalesRange range) => salesDashboard(
  range: range,
  revenue: (0, 0),
  orders: (0, 0),
  items: (0, 0),
  average: (null, null),
  rating: {
    'range': {
      'average': null,
      'count': 0,
      'previous_average': null,
      'previous_count': 0,
    },
    'all_time': {'average': null, 'count': 0},
  },
  reviews: [],
  byHour: List.filled(24, 0),
  topFoods: [],
);

PagedResult<PartnerReview> reviewPage(
  List<PartnerReview> items, {
  int current = 1,
  int last = 1,
}) => PagedResult(
  items: items,
  currentPage: current,
  lastPage: last,
  perPage: 20,
  total: items.length,
);

/// A [PartnerSalesRepository] whose every call is replaced by a test. Every
/// call is logged.
class FakeSalesRepo extends PartnerSalesRepository {
  FakeSalesRepo() : super(Dio());

  Future<SalesDashboard> Function(SalesRange range) onDashboard = (
    range,
  ) async => salesDashboard(range: range);
  Future<PagedResult<PartnerReview>> Function(int page) onReviews = (
    page,
  ) async => reviewPage([review()]);
  Future<SalesExport> Function(SalesRange range) onExport = (range) async =>
      SalesExport(
        'studyfuel-sales-${range.api}-2026-12-03.csv',
        Uint8List.fromList([0xEF, 0xBB, 0xBF, 0x61]),
      );

  final dashboardCalls = <SalesRange>[];
  final reviewCalls = <int>[];
  final exportCalls = <SalesRange>[];

  @override
  Future<SalesDashboard> dashboard(SalesRange range) {
    dashboardCalls.add(range);
    return onDashboard(range);
  }

  @override
  Future<PagedResult<PartnerReview>> reviews({int page = 1}) {
    reviewCalls.add(page);
    return onReviews(page);
  }

  @override
  Future<SalesExport> exportCsv(SalesRange range) {
    exportCalls.add(range);
    return onExport(range);
  }
}

class FakeCsvSharer implements CsvSharer {
  final shared = <SalesExport>[];
  Object? failWith;

  /// Completes to let a share finish (busy states).
  Future<void>? gate;

  @override
  Future<void> share(SalesExport file) async {
    await gate;
    final error = failWith;
    if (error != null) throw error;
    shared.add(file);
  }
}

/// 14:00 in the shop's zone, as an instant.
final salesNow = DateTime.utc(2026, 12, 3, 6);

List<Override> salesOverrides(FakeSalesRepo repo, FakeCsvSharer sharer) => [
  partnerSalesRepositoryProvider.overrideWithValue(repo),
  csvSharerProvider.overrideWithValue(sharer),
  clockProvider.overrideWithValue(() => salesNow),
];

/// Pumps the Sales screen as `/`, with the reviews list as a pushed route.
/// Returns the container, so a test can read the range or remount.
Future<ProviderContainer> pumpSales(
  WidgetTester tester,
  FakeSalesRepo repo, {
  FakeCsvSharer? sharer,
  Size size = portrait,
  double textScale = 1.0,
  ProviderContainer? container,
  Widget home = const MerchantSalesScreen(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c =
      container ??
      ProviderContainer(
        overrides: [
          await emptyPrefsOverride(),
          ...salesOverrides(repo, sharer ?? FakeCsvSharer()),
        ],
      );
  if (container == null) addTearDown(c.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: Routes.merchantReviews,
        builder: (_, _) => const PartnerReviewsScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: SfTheme.light(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await settle(tester);
  return c;
}
