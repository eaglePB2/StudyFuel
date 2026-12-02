import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

import '../../support/orders_fixtures.dart';

class _FakeRepo extends OrdersRepository {
  _FakeRepo() : super(Dio());

  Future<PagedResult<OrderSummary>> Function(OrdersScope, int)? onList;
  Future<PagedResult<Review>> Function(int, int)? onReviews;
  Future<Order> Function()? onGet;
  final listCalls = <(OrdersScope, int)>[];
  var gets = 0;
  (int, int, String?)? rated;

  @override
  Future<PagedResult<OrderSummary>> listOrders(
    OrdersScope scope, {
    int page = 1,
  }) {
    listCalls.add((scope, page));
    return onList!(scope, page);
  }

  @override
  Future<PagedResult<Review>> listFoodReviews(int foodId, {int page = 1}) =>
      onReviews!(foodId, page);

  @override
  Future<Order> getOrder(int id) {
    gets++;
    return onGet!();
  }

  @override
  Future<ItemRating> rateItem(
    int orderItemId, {
    required int stars,
    String? comment,
  }) async {
    rated = (orderItemId, stars, comment);
    return ItemRating.fromJson(ratingJson(stars: stars));
  }
}

PagedResult<OrderSummary> _page(
  List<int> ids, {
  int current = 1,
  int last = 1,
}) => PagedResult(
  items: [for (final i in ids) OrderSummary.fromJson(orderSummaryJson(id: i))],
  currentPage: current,
  lastPage: last,
  perPage: 15,
  total: ids.length,
);

ProviderContainer _c(_FakeRepo repo) {
  final c = ProviderContainer(
    overrides: [ordersRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(c.dispose);
  return c;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('list loads page 1, loadMore appends, hasMore ends', () async {
    final repo = _FakeRepo()
      ..onList = (s, p) async =>
          p == 1 ? _page([1, 2], last: 2) : _page([3], current: 2, last: 2);
    final c = _c(repo);
    final sub = c.listen(ordersListProvider(OrdersScope.active), (_, _) {});
    expect(sub.read().status, PagedStatus.loading);
    await _settle();
    expect(sub.read().items.map((o) => o.id), [1, 2]);
    expect(sub.read().hasMore, isTrue);

    final n = c.read(ordersListProvider(OrdersScope.active).notifier);
    await n.loadMore();
    expect(sub.read().items.map((o) => o.id), [1, 2, 3]);
    expect(sub.read().hasMore, isFalse);
    expect(repo.listCalls.last, (OrdersScope.active, 2));

    await n.loadMore();
    expect(repo.listCalls, hasLength(2), reason: 'no page 3');
  });

  test('first-page failure is an error state, retry recovers', () async {
    var fail = true;
    final repo = _FakeRepo()
      ..onList = (s, p) async {
        if (fail) throw const ApiNetworkException();
        return _page([1]);
      };
    final c = _c(repo);
    final sub = c.listen(ordersListProvider(OrdersScope.history), (_, _) {});
    await _settle();
    expect(sub.read().status, PagedStatus.error);
    expect(sub.read().error, isA<ApiNetworkException>());

    fail = false;
    await c.read(ordersListProvider(OrdersScope.history).notifier).retry();
    expect(sub.read().status, PagedStatus.loaded);
    expect(sub.read().items, hasLength(1));
  });

  test('loadMore failure keeps rows; retry fetches the same page', () async {
    var fail = true;
    final repo = _FakeRepo()
      ..onList = (s, p) async {
        if (p == 1) return _page([1], last: 2);
        if (fail) throw const ApiServerException(500);
        return _page([2], current: 2, last: 2);
      };
    final c = _c(repo);
    final sub = c.listen(ordersListProvider(OrdersScope.active), (_, _) {});
    await _settle();
    final n = c.read(ordersListProvider(OrdersScope.active).notifier);
    await n.loadMore();
    expect(sub.read().status, PagedStatus.loadMoreError);
    expect(sub.read().items, hasLength(1));

    fail = false;
    await n.retry();
    expect(sub.read().items.map((o) => o.id), [1, 2]);
  });

  test('refresh replaces rows silently and survives a failure', () async {
    var ids = [1, 2];
    var fail = false;
    final repo = _FakeRepo()
      ..onList = (s, p) async {
        if (fail) throw const ApiNetworkException();
        return _page(ids);
      };
    final c = _c(repo);
    final sub = c.listen(ordersListProvider(OrdersScope.active), (_, _) {});
    await _settle();
    final n = c.read(ordersListProvider(OrdersScope.active).notifier);

    ids = [2];
    final f = n.refresh();
    expect(sub.read().status, PagedStatus.loaded, reason: 'no loading flash');
    await f;
    expect(sub.read().items.map((o) => o.id), [2]);

    fail = true;
    await n.refresh();
    expect(sub.read().items, hasLength(1));
    expect(sub.read().status, PagedStatus.loaded);
    expect(sub.read().error, isNotNull);
  });

  test('poll keeps loaded pages; a failing poll keeps rows and records it', () async {
    var calls = 0;
    var fail = false;
    final repo = _FakeRepo()
      ..onList = (s, p) async {
        if (fail) throw const ApiNetworkException();
        calls++;
        return p == 1
            ? _page([1, 2], last: 2)
            : _page([3], current: 2, last: 2);
      };
    final c = _c(repo);
    final sub = c.listen(ordersListProvider(OrdersScope.active), (_, _) {});
    await _settle();
    final n = c.read(ordersListProvider(OrdersScope.active).notifier);
    await n.loadMore();
    expect(sub.read().items.map((o) => o.id), [1, 2, 3]);

    await n.poll();
    expect(sub.read().items.map((o) => o.id), [1, 2, 3]);
    expect(sub.read().page, 2);
    expect(sub.read().status, PagedStatus.loaded);

    fail = true;
    await n.poll();
    expect(sub.read().items, hasLength(3));
    expect(sub.read().status, PagedStatus.loaded);
    expect(sub.read().error, isNotNull);
    expect(calls, 4);

    fail = false;
    await n.poll();
    expect(sub.read().error, isNull);
  });

  test('reviews paginate by food id', () async {
    final repo = _FakeRepo()
      ..onReviews = (food, p) async => PagedResult(
        items: [Review.fromJson(reviewJson(id: food * 10 + p))],
        currentPage: p,
        lastPage: 2,
        perPage: 10,
        total: 2,
      );
    final c = _c(repo);
    final sub = c.listen(foodReviewsProvider(41), (_, _) {});
    await _settle();
    await c.read(foodReviewsProvider(41).notifier).loadMore();
    expect(sub.read().items.map((r) => r.id), [411, 412]);
  });

  test('overlapping detail loads: the newer response wins', () async {
    final gates = List.generate(3, (_) => Completer<Order>());
    var i = 0;
    final repo = _FakeRepo()..onGet = () => gates[i++].future;
    final c = _c(repo);
    final sub = c.listen(orderDetailProvider(501), (_, _) {});
    gates[0].complete(Order.fromJson(orderDetailJson(status: 'paid')));
    await c.read(orderDetailProvider(501).future);
    final n = c.read(orderDetailProvider(501).notifier);
    final older = n.refresh();
    final newer = n.refresh();
    gates[2].complete(Order.fromJson(orderDetailJson(status: 'ready')));
    await newer;
    gates[1].complete(Order.fromJson(orderDetailJson(status: 'preparing')));
    await older;
    expect(sub.read().requireValue.status, 'ready');
  });

  test('detail loads, refreshes, keeps data when a refresh fails', () async {
    var status = 'ready';
    var fail = false;
    final repo = _FakeRepo()
      ..onGet = () async {
        if (fail) throw const ApiNetworkException();
        return Order.fromJson(orderDetailJson(status: status));
      };
    final c = _c(repo);
    final sub = c.listen(orderDetailProvider(501), (_, _) {});
    await c.read(orderDetailProvider(501).future);
    expect(sub.read().requireValue.isActive, isTrue);

    status = 'collected';
    await c.read(orderDetailProvider(501).notifier).refresh();
    expect(sub.read().requireValue.isActive, isFalse);
    expect(sub.read().requireValue.canRate, isTrue);

    fail = true;
    await c.read(orderDetailProvider(501).notifier).refresh();
    expect(sub.read().hasError, isFalse);
    expect(sub.read().requireValue.status, 'collected');
  });

  test('detail first load failure is an AsyncError', () async {
    final repo = _FakeRepo()
      ..onGet = () async => throw const ApiNetworkException();
    final c = _c(repo);
    final sub = c.listen(orderDetailProvider(1), (_, _) {});
    await expectLater(
      c.read(orderDetailProvider(1).future),
      throwsA(isA<ApiNetworkException>()),
    );
    expect(sub.read().hasError, isTrue);
  });

  test('rate saves then reloads the order', () async {
    final repo = _FakeRepo()
      ..onGet = () async =>
          Order.fromJson(orderDetailJson(status: 'collected'));
    final c = _c(repo);
    final sub = c.listen(orderDetailProvider(501), (_, _) {});
    await c.read(orderDetailProvider(501).future);
    final r = await c
        .read(orderDetailProvider(501).notifier)
        .rate(9001, 4, comment: 'ok');
    expect(r.stars, 4);
    expect(repo.rated, (9001, 4, 'ok'));
    expect(repo.gets, 2);
    expect(sub.read().hasValue, isTrue);
  });
}
