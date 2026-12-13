import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/food_reviews_screen.dart';
import 'package:studyfuel/features/orders/order_details_screen.dart';

import 'browse_fixtures.dart';
import 'browse_harness.dart';
import 'cart_support.dart';
import 'orders_fixtures.dart' hide pageJson;

/// A phone-wide view tall enough that a whole page is built.
const tall = Size(360, 2400);

/// An [OrdersRepository] whose every call is replaced by a test. Calls are
/// counted in [lists], [gets] and [rated].
class FakeOrdersRepo extends OrdersRepository {
  FakeOrdersRepo() : super(Dio());

  Future<PagedResult<OrderSummary>> Function(OrdersScope scope, int page)
  onList = (scope, page) async => orderPage(const []);
  Future<PagedResult<Review>> Function(int foodId, int page) onReviews =
      (foodId, page) async => reviewPage(const []);
  Future<Order> Function(int id) onGet = (id) async =>
      Order.fromJson(orderDetailJson());
  Future<ItemRating> Function(int itemId, int stars, String? comment) onRate =
      (itemId, stars, comment) async => ItemRating.fromJson(ratingJson());

  final lists = <(OrdersScope, int)>[];
  var gets = 0;
  final rated = <(int, int, String?)>[];

  @override
  Future<PagedResult<OrderSummary>> listOrders(
    OrdersScope scope, {
    int page = 1,
  }) {
    lists.add((scope, page));
    return onList(scope, page);
  }

  @override
  Future<PagedResult<Review>> listFoodReviews(int foodId, {int page = 1}) =>
      onReviews(foodId, page);

  @override
  Future<Order> getOrder(int id) {
    gets++;
    return onGet(id);
  }

  @override
  Future<ItemRating> rateItem(
    int orderItemId, {
    required int stars,
    String? comment,
  }) {
    rated.add((orderItemId, stars, comment));
    return onRate(orderItemId, stars, comment);
  }
}

PagedResult<OrderSummary> orderPage(
  List<int> ids, {
  int current = 1,
  int last = 1,
  String status = 'ready',
  String? collectedAt,
  String? pickupAt,
}) => PagedResult(
  items: [
    for (final i in ids)
      OrderSummary.fromJson(
        orderSummaryJson(
          id: i,
          status: status,
          collectedAt: collectedAt,
          pickupAt: pickupAt,
        ),
      ),
  ],
  currentPage: current,
  lastPage: last,
  perPage: 15,
  total: ids.length,
);

PagedResult<Review> reviewPage(
  List<int> ids, {
  int current = 1,
  int last = 1,
}) => PagedResult(
  items: [for (final i in ids) Review.fromJson(reviewJson(id: i))],
  currentPage: current,
  lastPage: last,
  perPage: 10,
  total: ids.length,
);

/// Order detail of [status] with the matching actual times.
Order orderOf(
  String status, {
  String? pickupToken = 'tok43',
  Map<String, dynamic>? rating,
  String? pickupAt,
}) {
  const times = {
    'paid': '2026-12-01T09:01:10+08:00',
    'preparing': '2026-12-01T09:10:00+08:00',
    'ready': '2026-12-01T09:30:00+08:00',
    'collected': '2026-12-01T09:40:00+08:00',
  };
  const order = ['paid', 'preparing', 'ready', 'collected'];
  final reached = order.indexOf(status);
  return Order.fromJson({
    ...orderDetailJson(
      status: status,
      pickupToken: status == 'collected' ? null : pickupToken,
      rating: rating,
      pickupAt: pickupAt,
    ),
    'ready_at': '2026-12-01T09:31:10+08:00',
    'status_times': {
      for (var i = 0; i < order.length; i++)
        order[i]: i <= reached ? times[order[i]] : null,
    },
  });
}

/// Pumps a small router: `/` is [screen]; order details, food reviews and
/// stubs for the pages they link to are real routes. The browse API answers
/// from [browseAdapter] and orders from [repo].
Future<GoRouter> pumpOrders(
  WidgetTester tester,
  Widget screen,
  FakeOrdersRepo repo, {
  double textScale = 1.0,
  Size size = portrait,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget stub(GoRouterState s) =>
      Scaffold(body: Center(child: Text('page ${s.uri.path}')));
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => screen),
      GoRoute(
        path: '/student/orders/:id',
        builder: (context, state) => OrderDetailsScreen(
          id: int.tryParse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/foods/:id/reviews',
        builder: (context, state) => FoodReviewsScreen(
          id: int.tryParse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/foods/:id', builder: (context, state) => stub(state)),
      GoRoute(path: '/student/menu', builder: (context, state) => stub(state)),
      GoRoute(
        path: '/student/orders',
        builder: (context, state) => stub(state),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        await emptyPrefsOverride(),
        cartOwner(),
        dioProvider.overrideWithValue(browseDio(browseAdapter())),
        ordersRepositoryProvider.overrideWithValue(repo),
        ...overrides,
      ],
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
  return router;
}

/// Sends the app to the background (paused) or back to the foreground, via
/// the transitions Flutter requires.
void setBackground(WidgetTester tester, {required bool on}) {
  final steps = on
      ? [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]
      : [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ];
  steps.forEach(tester.binding.handleAppLifecycleStateChanged);
}
