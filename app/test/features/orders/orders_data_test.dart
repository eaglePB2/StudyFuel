import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/data/order_summary.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/data/review.dart';

import '../../support/auth_fixtures.dart' show offlineAdapter;
import '../../support/checkout_fixtures.dart';
import '../../support/fakes.dart';
import '../../support/orders_fixtures.dart';

Future<ApiException> _fails(Future<Object?> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    return e;
  }
  fail('expected an ApiException');
}

FakeAdapter _err(int status, String code, [Map<String, dynamic>? extra]) =>
    FakeAdapter.json(status, {'message': 'x', 'code': code, ...?extra});

void main() {
  group('models', () {
    test('OrderSummary', () {
      final o = OrderSummary.fromJson(orderSummaryJson());
      expect(o.status, OrderStatus.ready);
      expect(o.merchantId, 3);
      expect(o.itemCount, 3);
      expect(o.paidAt!.toUtc().hour, 1);
      expect(o.collectedAt, isNull);
    });

    test('OrderSummary rejects an unpaid status', () {
      expect(
        () => OrderSummary.fromJson(orderSummaryJson(status: 'expired')),
        throwsFormatException,
      );
    });

    test('Order detail with rating, token, status times', () {
      final o = Order.fromJson(
        orderDetailJson(status: 'collected', rating: ratingJson()),
      );
      expect(o.pickupToken, 'tok43');
      expect(o.statusTimes.preparing, isNotNull);
      expect(o.statusTimes.collected, isNull);
      expect(o.items.single.id, 9001);
      expect(o.items.single.rating!.stars, 4);
      expect(o.canRate, isTrue);
      expect(o.isActive, isFalse);
    });

    test('Order detail: null pickup_token and unrated line', () {
      final o = Order.fromJson(orderDetailJson(pickupToken: null));
      expect(o.pickupToken, isNull);
      expect(o.items.single.rating, isNull);
      expect(o.isActive, isTrue);
    });

    test('P4 order json still parses', () {
      final o = Order.fromJson(orderJson());
      expect(o.items.single.id, isNull);
      expect(o.canRate, isFalse);
      expect(o.isActive, isFalse);
      expect(o.orderStatus, isNull);
    });

    test('Review', () {
      final r = Review.fromJson(reviewJson());
      expect(r.reviewer, 'Aina R.');
      expect(r.stars, 5);
    });

    test('OrderStatus parsing and active', () {
      expect(OrderStatus.tryParse('paid'), OrderStatus.paid);
      expect(OrderStatus.paid.label, 'Order received');
      for (final s in ['pending_payment', 'expired', 'failed', 'pending']) {
        expect(OrderStatus.tryParse(s), isNull);
      }
      expect(OrderStatus.collected.isActive, isFalse);
      expect(OrderStatus.cancelled.isActive, isFalse);
      expect(OrderStatus.tryParseFulfilment('cancelled'), isNull);
      expect(OrderStatus.tryParseFulfilment('ready'), OrderStatus.ready);
    });

    test('refunded is a terminal, displayable status; unknown stays null', () {
      expect(OrderStatus.tryParse('refunded'), OrderStatus.refunded);
      expect(OrderStatus.refunded.isActive, isFalse);
      expect(
        OrderStatus.tryParseFulfilment('refunded'),
        OrderStatus.refunded,
      );
      expect(OrderStatus.tryParse('chargeback'), isNull);
    });

    test('refund parses on Order and OrderSummary; missing or null is null', () {
      const refund = {'at': '2026-12-02T10:00:00+08:00', 'reason': 'Stall closed'};
      final o = Order.fromJson({
        ...orderDetailJson(status: 'refunded'),
        'refund': refund,
      });
      expect(o.orderStatus, OrderStatus.refunded);
      expect(o.refund!.reason, 'Stall closed');
      expect(o.refund!.at, DateTime.parse('2026-12-02T10:00:00+08:00'));
      final s = OrderSummary.fromJson({
        ...orderSummaryJson(status: 'refunded'),
        'refund': refund,
      });
      expect(s.status, OrderStatus.refunded);
      expect(s.refund!.reason, 'Stall closed');
      expect(Order.fromJson(orderDetailJson()).refund, isNull);
      expect(
        Order.fromJson({...orderDetailJson(), 'refund': null}).refund,
        isNull,
      );
      expect(OrderSummary.fromJson(orderSummaryJson()).refund, isNull);
    });
  });

  group('repository', () {
    test('listOrders sends scope + page and parses the page', () async {
      final a = FakeAdapter.json(
        200,
        pageJson([orderSummaryJson()], page: 2, last: 3),
      );
      final r = await ordersRepo(a).listOrders(OrdersScope.history, page: 2);
      final req = a.requests.single;
      expect(req.method, 'GET');
      expect(req.path, '/v1/orders');
      expect(req.queryParameters, {'scope': 'history', 'page': 2});
      expect(r.items, hasLength(1));
      expect(r.hasMore, isTrue);
    });

    test('listOrders drops unpaid rows and keeps the rest', () async {
      final a = FakeAdapter.json(
        200,
        pageJson([
          orderSummaryJson(id: 1),
          orderSummaryJson(id: 2, status: 'cancelled'),
          orderSummaryJson(id: 3, status: 'pending_payment'),
          orderSummaryJson(id: 4, status: 'collected'),
        ]),
      );
      final r = await ordersRepo(a).listOrders(OrdersScope.active);
      expect(r.items.map((o) => o.id), [1, 4]);
    });

    test('getOrder', () async {
      final a = FakeAdapter.json(200, {'data': orderDetailJson()});
      final o = await ordersRepo(a).getOrder(501);
      expect(a.requests.single.path, '/v1/orders/501');
      expect(o.pickupToken, 'tok43');
    });

    test('rateItem PUTs stars and comment', () async {
      final a = FakeAdapter.json(200, {'data': ratingJson()});
      final r = await ordersRepo(a).rateItem(9001, stars: 4, comment: 'hi');
      final req = a.requests.single;
      expect(req.method, 'PUT');
      expect(req.path, '/v1/order-items/9001/rating');
      expect(req.data, {'stars': 4, 'comment': 'hi'});
      expect(r.stars, 4);
    });

    test('rateItem omits a null comment', () async {
      final a = FakeAdapter.json(200, {'data': ratingJson()});
      await ordersRepo(a).rateItem(9001, stars: 5);
      expect(a.requests.single.data, {'stars': 5});
    });

    test('listFoodReviews', () async {
      final a = FakeAdapter.json(200, pageJson([reviewJson()]));
      final r = await ordersRepo(a).listFoodReviews(41, page: 2);
      expect(a.requests.single.path, '/v1/foods/41/reviews');
      expect(a.requests.single.queryParameters, {'page': 2});
      expect(r.items.single.id, 77);
      expect(r.hasMore, isFalse);
    });

    test('404 not_found', () async {
      final e = await _fails(
        () => ordersRepo(_err(404, 'not_found')).getOrder(1),
      );
      expect(e.code, 'not_found');
    });

    test('422 order_not_collected', () async {
      final e = await _fails(
        () =>
            ordersRepo(_err(422, 'order_not_collected')).rateItem(1, stars: 3),
      );
      expect(e, isA<ApiValidationException>());
      expect(e.code, 'order_not_collected');
    });

    test('422 field errors', () async {
      final a = _err(422, 'validation_failed', {
        'errors': {
          'stars': ['The stars must be between 1 and 5.'],
        },
      });
      final e = await _fails(() => ordersRepo(a).rateItem(1, stars: 9));
      expect(e, isA<ApiValidationException>());
      expect((e as ApiValidationException).fieldErrors['stars'], isNotEmpty);
    });

    test('422 scope', () async {
      final e = await _fails(
        () => ordersRepo(
          _err(422, 'validation_failed'),
        ).listOrders(OrdersScope.active),
      );
      expect(e, isA<ApiValidationException>());
    });

    test('403 forbidden', () async {
      final e = await _fails(
        () => ordersRepo(_err(403, 'forbidden')).listOrders(OrdersScope.active),
      );
      expect(e, isA<ApiForbiddenException>());
    });

    test('network failure', () async {
      final e = await _fails(() => ordersRepo(offlineAdapter()).getOrder(1));
      expect(e, isA<ApiNetworkException>());
    });

    test('malformed body is an unknown error', () async {
      final e = await _fails(
        () => ordersRepo(FakeAdapter.json(200, {'data': 5})).getOrder(1),
      );
      expect(e, isA<ApiUnknownException>());
    });
  });
}
