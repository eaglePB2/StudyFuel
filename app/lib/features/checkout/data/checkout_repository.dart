import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => DioCheckoutRepository(ref.watch(dioProvider)),
);

/// 422 `cart_invalid`: the order rules failed. Carries the fresh quote.
class CartInvalidException implements Exception {
  const CartInvalidException(this.quote);

  final Quote quote;
}

/// 422 `slot_unavailable`: the chosen time is gone or full. [quote] is the
/// fresh quote when the server sent one (create does, capture does not).
class SlotUnavailableException implements Exception {
  const SlotUnavailableException([this.quote]);

  final Quote? quote;
}

/// 422 `amount_too_small`: the total is below the gateway's smallest charge.
/// [minimumSen] is the server's figure (config, never hard-coded here).
class AmountTooSmallException implements Exception {
  const AmountTooSmallException(this.minimumSen);

  final int minimumSen;
}

/// The endpoints of docs/api/checkout-v1.md. Failures are thrown as an
/// [ApiException], or a [CartInvalidException] for `cart_invalid` and an
/// [AmountTooSmallException] for `amount_too_small`.
abstract interface class CheckoutRepository {
  Future<Quote> quote(CartState cart);
  Future<CreatedOrder> createOrder(CartState cart, {DateTime? pickupAt});
  Future<Order> capture(int orderId);
  Future<Order> cancel(int orderId);
}

class DioCheckoutRepository implements CheckoutRepository {
  const DioCheckoutRepository(this._dio);

  static const _base = '/v1';

  final Dio _dio;

  @override
  Future<Quote> quote(CartState cart) => _send(
    () => _dio.post<dynamic>('$_base/checkout/quote', data: _body(cart)),
    (b) => Quote.fromJson(asMap(b)['data']),
  );

  @override
  Future<CreatedOrder> createOrder(CartState cart, {DateTime? pickupAt}) =>
      _send(
        () => _dio.post<dynamic>(
          '$_base/orders',
          data: {
            ..._body(cart),
            if (pickupAt != null)
              'pickup_at': pickupAt.toUtc().toIso8601String(),
          },
        ),
        CreatedOrder.fromJson,
      );

  @override
  Future<Order> capture(int orderId) => _send(
    () => _dio.post<dynamic>('$_base/orders/$orderId/capture'),
    (b) => Order.fromJson(asMap(b)['data']),
  );

  @override
  Future<Order> cancel(int orderId) => _send(
    () => _dio.post<dynamic>('$_base/orders/$orderId/cancel'),
    (b) => Order.fromJson(asMap(b)['data']),
  );

  static Map<String, dynamic> _body(CartState cart) => {
    'merchant_id': cart.merchantId,
    'items': [
      for (final l in cart.lines) {'food_id': l.foodId, 'quantity': l.qty},
    ],
  };

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object? body) decode,
  ) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on DioException catch (e) {
      throw _translate(e);
    }
    try {
      return decode(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }

  /// Keeps what the shared client drops: the `quote` of a `cart_invalid` and
  /// the `payment_gateway_error` code of a 502.
  static Object _translate(DioException e) {
    final api = ApiException.of(e);
    final data = e.response?.data;
    final body = data is Map ? data.cast<String, dynamic>() : null;
    if (api.code == 'cart_invalid' && body?['quote'] != null) {
      try {
        return CartInvalidException(Quote.fromJson(body!['quote']));
      } on FormatException {
        return const ApiUnknownException();
      }
    }
    if (api.code == 'amount_too_small' && body?['minimum_sen'] is int) {
      return AmountTooSmallException(body!['minimum_sen'] as int);
    }
    if (api.code == 'slot_unavailable') {
      try {
        final quote = body?['quote'];
        return SlotUnavailableException(
          quote == null ? null : Quote.fromJson(quote),
        );
      } on FormatException {
        return const SlotUnavailableException();
      }
    }
    if (api is ApiServerException && body?['code'] == 'payment_gateway_error') {
      return ApiUnknownException(
        body!['message'] is String
            ? body['message'] as String
            : 'The payment service is not responding.',
        'payment_gateway_error',
      );
    }
    return api;
  }
}
