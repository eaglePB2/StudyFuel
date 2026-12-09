import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import '../../support/auth_fixtures.dart';
import '../../support/browse_fixtures.dart' show pageJson;
import '../../support/fakes.dart';
import '../../support/partner_harness.dart';

PartnerOrdersRepository _repo(FakeAdapter adapter) => PartnerOrdersRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);

FakeAdapter _handover(ResponseBody Function() reply) =>
    routedAdapter({'POST /v1/partner/handover': (_) => reply()});

void main() {
  group('PartnerOrder.fromJson', () {
    test('reads the contract example', () {
      final o = PartnerOrder.fromJson(
        partnerOrderJson(id: 501, status: 'preparing'),
      );
      expect(o.id, 501);
      expect(o.code, 'SF-7K3Q9P');
      expect(o.status, OrderStatus.preparing);
      expect(o.customer, 'Aina R.');
      expect(o.items.map((i) => (i.quantity, i.name)), [
        (2, 'Nasi Lemak Ayam'),
        (1, 'Teh Tarik'),
      ]);
      expect(o.itemCount, 3);
      expect(o.totalSen, 1950);
      expect(o.paidAt, DateTime.parse('2026-12-02T09:01:10+08:00'));
      expect(o.readyAt, DateTime.parse('2026-12-02T09:31:10+08:00'));
      expect(o.statusTimes.paid, isNotNull);
      expect(o.statusTimes.ready, isNull);
      expect(o.itemsSummary, '2 x Nasi Lemak Ayam, 1 x Teh Tarik');
    });

    test('a collected order carries its handover time', () {
      final o = PartnerOrder.fromJson(
        partnerOrderJson(
          status: 'collected',
          collectedAt: '2026-12-02T09:40:00+08:00',
        ),
      );
      expect(
        o.statusTimes.collected,
        DateTime.parse('2026-12-02T09:40:00+08:00'),
      );
    });

    test('refunded parses with refunded_at; absent refunded_at is null', () {
      final o = PartnerOrder.fromJson(
        partnerOrderJson(
          status: 'refunded',
          refundedAt: '2026-12-02T10:00:00+08:00',
        ),
      );
      expect(o.status, OrderStatus.refunded);
      expect(o.refundedAt, DateTime.parse('2026-12-02T10:00:00+08:00'));
      expect(PartnerOrder.fromJson(partnerOrderJson()).refundedAt, isNull);
      expect(
        PartnerOrder.fromJson(partnerOrderJson()..remove('refunded_at'))
            .refundedAt,
        isNull,
      );
    });

    test('an unknown status or a missing field is a FormatException', () {
      expect(
        () =>
            PartnerOrder.fromJson(partnerOrderJson(status: 'pending_payment')),
        throwsFormatException,
      );
      expect(
        () => PartnerOrder.fromJson(partnerOrderJson()..remove('customer')),
        throwsFormatException,
      );
    });
  });

  group('PartnerOrdersRepository', () {
    test('listOrders sends scope and page, decodes the page', () async {
      final adapter = routedAdapter({
        'GET /v1/partner/orders': (_) => jsonResponse(
          200,
          pageJson([partnerOrderJson()], current: 2, last: 3),
        ),
      });
      final page = await _repo(adapter)
          .listOrders(OrdersScope.history, page: 2);
      expect(adapter.requests.single.queryParameters, {
        'scope': 'history',
        'page': 2,
      });
      expect(page.items.single.code, 'SF-7K3Q9P');
      expect(page.hasMore, isTrue);
    });

    test('advance posts the target status', () async {
      final adapter = routedAdapter({
        'POST /v1/partner/orders/501/advance': (_) =>
            jsonResponse(200, {'data': partnerOrderJson(status: 'preparing')}),
      });
      final o = await _repo(adapter).advance(501, OrderStatus.preparing);
      expect(adapter.requests.single.data, {'status': 'preparing'});
      expect(o.status, OrderStatus.preparing);
    });

    test('advance 422 invalid_transition is an ApiValidationException', () {
      final adapter = routedAdapter({
        'POST /v1/partner/orders/501/advance': (_) =>
            jsonResponse(422, {'message': 'No.', 'code': 'invalid_transition'}),
      });
      expect(
        _repo(adapter).advance(501, OrderStatus.ready),
        throwsA(
          isA<ApiValidationException>().having(
            (e) => e.code,
            'code',
            'invalid_transition',
          ),
        ),
      );
    });

    test('handover by token sends only pickup_token', () async {
      final adapter = _handover(
        () =>
            jsonResponse(200, {'data': partnerOrderJson(status: 'collected')}),
      );
      final r = await _repo(adapter).handover(pickupToken: 'tok');
      expect(adapter.requests.single.data, {'pickup_token': 'tok'});
      expect(r, isA<HandedOver>());
    });

    test('handover by code sends only code', () async {
      final adapter = _handover(
        () =>
            jsonResponse(200, {'data': partnerOrderJson(status: 'collected')}),
      );
      await _repo(adapter).handover(code: '7K3Q9P');
      expect(adapter.requests.single.data, {'code': '7K3Q9P'});
    });

    test('handover 422 already_collected returns the order', () async {
      final adapter = _handover(
        () => jsonResponse(422, {
          'message': 'Already collected.',
          'code': 'already_collected',
          'order': partnerOrderJson(
            status: 'collected',
            collectedAt: '2026-12-02T09:40:00+08:00',
          ),
        }),
      );
      final r = await _repo(adapter).handover(code: '7K3Q9P');
      expect(r, isA<AlreadyCollected>());
      expect(
        (r as AlreadyCollected).order.statusTimes.collected,
        DateTime.parse('2026-12-02T09:40:00+08:00'),
      );
    });

    test('handover 404 not_found is HandoverNotFound', () async {
      final adapter = _handover(
        () => jsonResponse(404, {'message': 'x', 'code': 'not_found'}),
      );
      expect(
        await _repo(adapter).handover(code: '7K3Q9P'),
        isA<HandoverNotFound>(),
      );
    });

    test('handover field validation, throttling and outages throw', () async {
      Future<void> expectThrows(ResponseBody body, Matcher type) => expectLater(
        _repo(_handover(() => body)).handover(code: '7K3Q9P'),
        throwsA(type),
      );

      await expectThrows(
        jsonResponse(422, {
          'message': 'bad',
          'errors': {
            'code': ['bad'],
          },
        }),
        isA<ApiValidationException>(),
      );
      await expectThrows(
        jsonResponse(429, {'message': 'slow'}),
        isA<ApiThrottledException>(),
      );
      await expectThrows(jsonResponse(500), isA<ApiServerException>());
    });

    test('a malformed already_collected body still throws', () {
      final adapter = _handover(
        () => jsonResponse(422, {
          'message': 'Already collected.',
          'code': 'already_collected',
        }),
      );
      expect(
        _repo(adapter).handover(code: '7K3Q9P'),
        throwsA(isA<ApiValidationException>()),
      );
    });
  });
}
