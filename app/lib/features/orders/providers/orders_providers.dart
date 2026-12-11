import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// Orders list of one scope (active or history).
final ordersListProvider = NotifierProvider.autoDispose
    .family<OrdersListNotifier, PagedState<OrderSummary>, OrdersScope>(
      OrdersListNotifier.new,
    );

class OrdersListNotifier extends PagedNotifier<OrderSummary> {
  OrdersListNotifier(this.scope);

  final OrdersScope scope;

  @override
  Future<PagedResult<OrderSummary>> fetch(int page) =>
      ref.read(ordersRepositoryProvider).listOrders(scope, page: page);
}

/// Reviews of one food.
final foodReviewsProvider = NotifierProvider.autoDispose
    .family<FoodReviewsNotifier, PagedState<Review>, int>(
      FoodReviewsNotifier.new,
    );

class FoodReviewsNotifier extends PagedNotifier<Review> {
  FoodReviewsNotifier(this.foodId);

  final int foodId;

  @override
  Future<PagedResult<Review>> fetch(int page) =>
      ref.read(ordersRepositoryProvider).listFoodReviews(foodId, page: page);
}

/// One order's detail by id.
final orderDetailProvider = AsyncNotifierProvider.autoDispose
    .family<OrderDetailNotifier, Order, int>(
      OrderDetailNotifier.new,
      // Show the error at once (the screen has a retry); no hidden backoff.
      retry: (_, _) => null,
    );

/// True while the last poll of an order failed, so the page can say its data
/// may be stale. Cleared by the next successful load.
final orderStaleProvider = NotifierProvider.autoDispose.family<_Flag, bool, int>(
  (_) => _Flag(),
);

class _Flag extends Notifier<bool> {
  @override
  bool build() => false;

  void set({required bool value}) => state = value;
}

class OrderDetailNotifier extends AsyncNotifier<Order> {
  OrderDetailNotifier(this.orderId);

  final int orderId;

  OrdersRepository get _repo => ref.read(ordersRepositoryProvider);

  /// Bumped per load; a response for an older load is dropped.
  int _seq = 0;

  @override
  Future<Order> build() {
    _seq++;
    return _repo.getOrder(orderId);
  }

  /// Re-fetches without a loading flash. A failure keeps the order on
  /// screen, flagged stale (the next poll retries).
  Future<void> refresh() async {
    final seq = ++_seq;
    try {
      final order = await _repo.getOrder(orderId);
      if (ref.mounted && seq == _seq) {
        state = AsyncData(order);
        ref.read(orderStaleProvider(orderId).notifier).set(value: false);
      }
    } on Object {
      if (ref.mounted) {
        ref.read(orderStaleProvider(orderId).notifier).set(value: true);
      }
    }
  }

  /// Saves the rating of a line, then reloads the order. Throws an
  /// `ApiException` (show `OrdersMessages.messageFor`).
  Future<ItemRating> rate(int orderItemId, int stars, {String? comment}) async {
    final r = await _repo.rateItem(orderItemId, stars: stars, comment: comment);
    await refresh();
    return r;
  }
}
