import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/review.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(dioProvider)),
);

enum OrdersScope { active, history }

/// The endpoints of docs/api/orders-v1.md. Every failure is thrown as an
/// [ApiException] (`order_not_collected` is an [ApiValidationException]).
class OrdersRepository {
  const OrdersRepository(this._dio);

  static const _base = '/v1';

  final Dio _dio;

  Future<PagedResult<OrderSummary>> listOrders(
    OrdersScope scope, {
    int page = 1,
  }) => _send(
    () => _dio.get<dynamic>(
      '$_base/orders',
      queryParameters: <String, dynamic>{'scope': scope.name, 'page': page},
    ),
    (b) {
      // Unpaid rows are never displayed: drop them instead of failing the page.
      final m = asMap(b);
      final rows = (m['data'] as List).where(
        (r) =>
            r is Map &&
            OrderStatus.tryParseFulfilment(r['status'] as String?) != null,
      );
      return PagedResult.fromJson({
        ...m,
        'data': rows.toList(),
      }, OrderSummary.fromJson);
    },
  );

  Future<Order> getOrder(int id) => _send(
    () => _dio.get<dynamic>('$_base/orders/$id'),
    (b) => Order.fromJson(asMap(b)['data']),
  );

  Future<ItemRating> rateItem(
    int orderItemId, {
    required int stars,
    String? comment,
  }) => _send(
    () => _dio.put<dynamic>(
      '$_base/order-items/$orderItemId/rating',
      data: <String, dynamic>{'stars': stars, 'comment': ?comment},
    ),
    (b) => ItemRating.fromJson(asMap(b)['data']),
  );

  Future<PagedResult<Review>> listFoodReviews(int foodId, {int page = 1}) =>
      _send(
        () => _dio.get<dynamic>(
          '$_base/foods/$foodId/reviews',
          queryParameters: <String, dynamic>{'page': page},
        ),
        (b) => PagedResult.fromJson(b, Review.fromJson),
      );

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object? body) decode,
  ) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    try {
      return decode(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}
