import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

import '../../support/auth_fixtures.dart' show offlineAdapter;
import '../../support/checkout_fixtures.dart';
import '../../support/fakes.dart';

CheckoutRepository _repo(FakeAdapter adapter) => DioCheckoutRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);

Future<Object> _fails(Future<Object?> Function() call) async {
  try {
    await call();
  } on Object catch (e) {
    return e;
  }
  fail('expected a failure');
}

Future<ApiException> _failsApi(Future<Object?> Function() call) async {
  final e = await _fails(call);
  expect(e, isA<ApiException>());
  return e as ApiException;
}

FakeAdapter _error(int status, String code, [Map<String, dynamic>? extra]) =>
    FakeAdapter.json(status, {'message': 'Nope.', 'code': code, ...?extra});

void main() {
  final cart = cartOf(lines: [nasiLemak(), tehTarik()]);

  group('quote', () {
    test('POST /v1/checkout/quote sends food ids and quantities', () async {
      final adapter = FakeAdapter.json(200, {
        'data': quoteJson(
          lines: [
            quoteLineJson(),
            quoteLineJson(
              foodId: 44,
              name: 'Teh Tarik',
              price: 250,
              qty: 1,
              stock: 0,
              problem: 'sold_out',
            ),
          ],
          total: 1700,
        ),
      });
      final q = await _repo(adapter).quote(cart);
      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.path, '/v1/checkout/quote');
      expect(req.data, {
        'merchant_id': 3,
        'items': [
          {'food_id': 41, 'quantity': 2},
          {'food_id': 44, 'quantity': 1},
        ],
      });
      expect(q.merchant.name, 'Kopi Corner (demo)');
      expect(q.totalSen, 1700);
      expect(q.prepMinutes, 30);
      expect(q.canOrder, isFalse);
      expect(q.blocking, isNull);
      expect(q.lines.first.problem, isNull);
      expect(q.lines.last.problem, LineProblem.soldOut);
      expect(q.lines.last.stock, 0);
    });

    test(
      'parses blocking and an unavailable line without name or price',
      () async {
        final adapter = FakeAdapter.json(200, {
          'data': quoteJson(
            blocking: 'closing_soon',
            lines: [
              quoteLineJson(
                foodId: 9,
                name: null,
                price: null,
                problem: 'unavailable',
              ),
              quoteLineJson(problem: 'insufficient_stock', stock: 1),
            ],
          ),
        });
        final q = await _repo(adapter).quote(cart);
        expect(q.blocking, QuoteBlocking.closingSoon);
        expect(q.lines.first.name, isNull);
        expect(q.lines.first.unitPriceSen, isNull);
        expect(q.lines.first.problem, LineProblem.unavailable);
        expect(q.lines.last.problem, LineProblem.insufficientStock);
      },
    );

    test('an unknown problem code is an unexpected response', () async {
      final adapter = FakeAdapter.json(200, {
        'data': quoteJson(lines: [quoteLineJson(problem: 'weird')]),
      });
      final e = await _failsApi(() => _repo(adapter).quote(cart));
      expect(e, isA<ApiUnknownException>());
    });

    test('404 not_found', () async {
      final e = await _failsApi(
        () => _repo(_error(404, 'not_found')).quote(cart),
      );
      expect(e.code, 'not_found');
    });

    test('422 validation keeps its field errors', () async {
      final adapter = FakeAdapter.json(422, {
        'message': 'Invalid.',
        'errors': {
          'items': ['Too many.'],
        },
      });
      final e = await _failsApi(() => _repo(adapter).quote(cart));
      expect(e, isA<ApiValidationException>());
      expect((e as ApiValidationException).fieldErrors['items'], ['Too many.']);
    });

    test('403 forbidden', () async {
      final e = await _failsApi(
        () => _repo(_error(403, 'forbidden')).quote(cart),
      );
      expect(e, isA<ApiForbiddenException>());
      expect(e.code, 'forbidden');
    });

    test('offline is a network error', () async {
      final e = await _failsApi(() => _repo(offlineAdapter()).quote(cart));
      expect(e, isA<ApiNetworkException>());
    });
  });

  group('createOrder', () {
    test('POST /v1/orders parses the order and the payment urls', () async {
      final adapter = FakeAdapter.json(201, createdOrderJson());
      final created = await _repo(adapter).createOrder(cart);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/orders');
      expect(created.order.id, 501);
      expect(created.order.code, 'SF-7K3Q9P');
      expect(created.order.status, 'pending_payment');
      expect(created.order.items.single.name, 'Nasi Lemak Ayam');
      expect(created.order.paidAt, isNull);
      expect(created.order.readyAt, isNull);
      expect(created.payment.approveUrl, approveUrl);
      expect(created.payment.returnUrl, returnUrl);
      expect(created.payment.cancelUrl, cancelUrl);
    });

    test('422 cart_invalid carries the quote', () async {
      final adapter = _error(422, 'cart_invalid', {
        'quote': quoteJson(
          lines: [quoteLineJson(problem: 'sold_out', stock: 0)],
          total: 0,
        ),
      });
      final e = await _fails(() => _repo(adapter).createOrder(cart));
      expect(e, isA<CartInvalidException>());
      final quote = (e as CartInvalidException).quote;
      expect(quote.canOrder, isFalse);
      expect(quote.lines.single.problem, LineProblem.soldOut);
    });

    // SF-P4-CHKO-138
    test('422 amount_too_small carries the server minimum', () async {
      final adapter = _error(422, 'amount_too_small', {'minimum_sen': 200});
      final e = await _fails(() => _repo(adapter).createOrder(cart));
      expect((e as AmountTooSmallException).minimumSen, 200);
    });

    // SF-P4-CHKO-138
    test('amount_too_small without minimum_sen stays a plain 422', () async {
      final e = await _failsApi(
        () => _repo(_error(422, 'amount_too_small')).createOrder(cart),
      );
      expect(e.code, 'amount_too_small');
    });

    test('cart_invalid without a readable quote is an unknown error', () async {
      final e = await _failsApi(
        () => _repo(_error(422, 'cart_invalid')).createOrder(cart),
      );
      expect(e.code, 'cart_invalid');
    });

    test('502 payment_gateway_error keeps its code', () async {
      final e = await _failsApi(
        () => _repo(_error(502, 'payment_gateway_error')).createOrder(cart),
      );
      expect(e.code, 'payment_gateway_error');
    });

    test('a 502 without the code is a plain server error', () async {
      final e = await _failsApi(
        () => _repo(FakeAdapter.json(502, 'bad gateway')).createOrder(cart),
      );
      expect(e, isA<ApiServerException>());
    });

    test('403 forbidden', () async {
      final e = await _failsApi(
        () => _repo(_error(403, 'forbidden')).createOrder(cart),
      );
      expect(e, isA<ApiForbiddenException>());
    });

    test('429 throttled', () async {
      final e = await _failsApi(
        () => _repo(_error(429, 'throttled')).createOrder(cart),
      );
      expect(e, isA<ApiThrottledException>());
    });
  });

  group('capture', () {
    test('POST /v1/orders/501/capture returns the paid order', () async {
      final adapter = FakeAdapter.json(200, {'data': paidOrderJson()});
      final order = await _repo(adapter).capture(501);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/orders/501/capture');
      expect(order.status, 'paid');
      expect(order.paidAt, DateTime.parse('2026-11-30T09:01:10+08:00'));
      expect(order.readyAt, DateTime.parse('2026-11-30T09:31:10+08:00'));
    });

    for (final code in [
      'order_expired',
      'order_not_payable',
      'out_of_stock',
      'payment_declined',
    ]) {
      test('422 $code', () async {
        final e = await _failsApi(() => _repo(_error(422, code)).capture(501));
        expect(e, isA<ApiValidationException>());
        expect(e.code, code);
      });
    }

    test('502 payment_gateway_error', () async {
      final e = await _failsApi(
        () => _repo(_error(502, 'payment_gateway_error')).capture(501),
      );
      expect(e.code, 'payment_gateway_error');
    });

    test('404 not_found (someone else\'s order)', () async {
      final e = await _failsApi(
        () => _repo(_error(404, 'not_found')).capture(501),
      );
      expect(e.code, 'not_found');
    });

    test('403 forbidden', () async {
      final e = await _failsApi(
        () => _repo(_error(403, 'forbidden')).capture(501),
      );
      expect(e, isA<ApiForbiddenException>());
    });

    test('a body that is not an order is an unexpected response', () async {
      final e = await _failsApi(
        () => _repo(FakeAdapter.json(200, {'data': 'x'})).capture(501),
      );
      expect(e, isA<ApiUnknownException>());
    });
  });

  group('cancel', () {
    test('POST /v1/orders/501/cancel', () async {
      final adapter = FakeAdapter.json(200, {
        'data': orderJson(status: 'cancelled'),
      });
      final order = await _repo(adapter).cancel(501);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/orders/501/cancel');
      expect(order.status, 'cancelled');
    });

    test('422 order_not_payable', () async {
      final e = await _failsApi(
        () => _repo(_error(422, 'order_not_payable')).cancel(501),
      );
      expect(e.code, 'order_not_payable');
    });

    test('404 not_found', () async {
      final e = await _failsApi(
        () => _repo(_error(404, 'not_found')).cancel(501),
      );
      expect(e.code, 'not_found');
    });
  });
  group('pickup slots', () {
    test('quote parses slots, ascending, with availability', () async {
      final adapter = FakeAdapter.json(200, {
        'data': quoteJson(
          slots: [slotJson(12, 30), slotJson(12, 45, available: false)],
        ),
      });
      final q = await _repo(adapter).quote(cart);
      expect(q.slots.map((s) => s.available), [true, false]);
      expect(q.slots.first.pickupAt, DateTime.utc(2026, 12, 13, 4, 30));
    });

    test('a quote without slots has none', () async {
      final json = quoteJson()..remove('slots');
      final q = Quote.fromJson(json);
      expect(q.slots, isEmpty);
    });

    test('createOrder sends pickup_at as UTC, and omits it for ASAP', () async {
      final adapter = FakeAdapter.json(201, createdOrderJson());
      final slot = DateTime.utc(2026, 12, 13, 4, 30);
      await _repo(adapter).createOrder(cart, pickupAt: slot);
      expect(
        (adapter.requests.single.data as Map)['pickup_at'],
        slot.toUtc().toIso8601String(),
      );
      final asap = FakeAdapter.json(201, createdOrderJson());
      await _repo(asap).createOrder(cart);
      expect(
        (asap.requests.single.data as Map).containsKey('pickup_at'),
        false,
      );
    });

    test('422 slot_unavailable at create carries the fresh quote', () async {
      final adapter = _error(422, 'slot_unavailable', {
        'quote': quoteJson(slots: [slotJson(13, 0)]),
      });
      final e = await _fails(() => _repo(adapter).createOrder(cart));
      expect(e, isA<SlotUnavailableException>());
      expect((e as SlotUnavailableException).quote!.slots, hasLength(1));
    });

    test('422 slot_unavailable at capture has no quote', () async {
      final e = await _fails(
        () => _repo(_error(422, 'slot_unavailable')).capture(501),
      );
      expect(e, isA<SlotUnavailableException>());
      expect((e as SlotUnavailableException).quote, isNull);
    });
  });
}
