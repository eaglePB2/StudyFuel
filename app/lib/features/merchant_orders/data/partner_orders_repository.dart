import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart'
    show OrdersScope;

final partnerOrdersRepositoryProvider = Provider<PartnerOrdersRepository>(
  (ref) => PartnerOrdersRepository(ref.watch(dioProvider)),
);

/// Outcome of a handover. The repository returns the first three; the
/// submit function adds [HandoverFailed] for every other error.
sealed class HandoverResult {
  const HandoverResult();
}

final class HandedOver extends HandoverResult {
  const HandedOver(this.order);

  final PartnerOrder order;
}

/// 422 `already_collected`: [order] shows when it was handed over.
final class AlreadyCollected extends HandoverResult {
  const AlreadyCollected(this.order);

  final PartnerOrder order;
}

/// 404: unknown code or token, or another stall's order.
final class HandoverNotFound extends HandoverResult {
  const HandoverNotFound();
}

final class HandoverFailed extends HandoverResult {
  const HandoverFailed(this.error);

  final ApiException error;
}

/// The endpoints of docs/api/partner-orders-v1.md. Failures are thrown as
/// [ApiException] (`invalid_transition` is an [ApiValidationException]).
class PartnerOrdersRepository {
  const PartnerOrdersRepository(this._dio);

  static const _base = '/v1/partner';

  final Dio _dio;

  Future<PagedResult<PartnerOrder>> listOrders(
    OrdersScope scope, {
    int page = 1,
  }) => _send(
    () => _dio.get<dynamic>(
      '$_base/orders',
      queryParameters: <String, dynamic>{'scope': scope.name, 'page': page},
    ),
    (b) => PagedResult.fromJson(b, PartnerOrder.fromJson),
  );

  /// Moves an order forward to `preparing` or `ready`.
  Future<PartnerOrder> advance(int id, OrderStatus status) => _send(
    () => _dio.post<dynamic>(
      '$_base/orders/$id/advance',
      data: <String, dynamic>{'status': status.name},
    ),
    (b) => PartnerOrder.fromJson(asMap(b)['data']),
  );

  /// Hands over by exactly one of [pickupToken] (the part after
  /// `studyfuel:pickup:`) or [code] (six characters, without `SF-`).
  Future<HandoverResult> handover({String? pickupToken, String? code}) async {
    assert((pickupToken == null) != (code == null), 'exactly one of the two');
    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        '$_base/handover',
        data: <String, dynamic>{'pickup_token': ?pickupToken, 'code': ?code},
      );
    } on Object catch (e) {
      final api = ApiException.of(e);
      if (api.code == 'not_found') return const HandoverNotFound();
      final collected = api.code == 'already_collected' && e is DioException
          ? _orderIn(e.response?.data)
          : null;
      if (collected != null) return AlreadyCollected(collected);
      throw api;
    }
    return HandedOver(
      _decode(response, (b) => PartnerOrder.fromJson(asMap(b)['data'])),
    );
  }

  /// The order of a 422 `already_collected` body, or null if malformed.
  PartnerOrder? _orderIn(Object? body) {
    try {
      return PartnerOrder.fromJson(asMap(body)['order']);
    } on Object {
      return null;
    }
  }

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
    return _decode(response, decode);
  }

  T _decode<T>(Response<dynamic> response, T Function(Object? body) decode) {
    try {
      return decode(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}
