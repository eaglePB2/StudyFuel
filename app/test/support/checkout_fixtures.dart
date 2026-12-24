import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';
import 'package:studyfuel/features/checkout/payment_web_view_factory.dart';

import 'browse_fixtures.dart';

const returnUrl = 'http://10.0.2.2:8000/payments/return?order=501';
const cancelUrl = 'http://10.0.2.2:8000/payments/cancel?order=501';
const approveUrl = 'https://www.sandbox.paypal.com/checkoutnow?token=T1';

/// A cart with Nasi Lemak Ayam x2 from Kopi Corner (demo) unless told otherwise.
CartState cartOf({
  int merchantId = 3,
  String merchant = 'Kopi Corner (demo)',
  List<CartLine>? lines,
}) => CartState(
  merchantId: merchantId,
  merchantName: merchant,
  lines: lines ?? [nasiLemak()],
);

CartLine nasiLemak({int qty = 2, int price = 850}) => CartLine(
  foodId: 41,
  name: 'Nasi Lemak Ayam',
  cachedPriceSen: price,
  qty: qty,
);

CartLine tehTarik({int qty = 1}) =>
    CartLine(foodId: 44, name: 'Teh Tarik', cachedPriceSen: 250, qty: qty);

Map<String, dynamic> quoteLineJson({
  int foodId = 41,
  String? name = 'Nasi Lemak Ayam',
  int? price = 850,
  int qty = 2,
  int stock = 12,
  String? problem,
}) => {
  'food_id': foodId,
  'name': name,
  'unit_price_sen': price,
  'quantity': qty,
  'line_total_sen': problem == null && price != null ? price * qty : 0,
  'stock': stock,
  'problem': problem,
};

Map<String, dynamic> quoteJson({
  List<Map<String, dynamic>>? lines,
  int total = 1700,
  String? blocking,
  bool? canOrder,
  bool open = true,
  List<Map<String, dynamic>> slots = const [],
}) {
  final ls = lines ?? [quoteLineJson()];
  return {
    'merchant': merchantSummaryJson(open: open),
    'lines': ls,
    'total_sen': total,
    'blocking': blocking,
    'can_order':
        canOrder ?? (blocking == null && ls.every((l) => l['problem'] == null)),
    'prep_minutes': 30,
    'slots': slots,
  };
}

Quote quoteOf({
  List<Map<String, dynamic>>? lines,
  int total = 1700,
  String? blocking,
  bool? canOrder,
  List<Map<String, dynamic>> slots = const [],
}) => Quote.fromJson(
  quoteJson(
    lines: lines,
    total: total,
    blocking: blocking,
    canOrder: canOrder,
    slots: slots,
  ),
);

/// A slot of today as the quote lists it; [hour]:[minute] local time.
Map<String, dynamic> slotJson(int hour, int minute, {bool available = true}) =>
    {
      'pickup_at':
          '2026-12-13T${hour.toString().padLeft(2, '0')}:'
          '${minute.toString().padLeft(2, '0')}:00+08:00',
      'available': available,
    };

Map<String, dynamic> orderJson({
  String status = 'pending_payment',
  String? paidAt,
  String? readyAt,
  String? pickupAt,
  String expiresAt = '2099-01-01T09:15:00+08:00',
}) => {
  'id': 501,
  'code': 'SF-7K3Q9P',
  'status': status,
  'merchant': {'id': 3, 'name': 'Kopi Corner (demo)'},
  'items': [
    {
      'food_id': 41,
      'name': 'Nasi Lemak Ayam',
      'unit_price_sen': 850,
      'quantity': 2,
      'line_total_sen': 1700,
    },
  ],
  'total_sen': 1700,
  'created_at': '2026-11-30T09:00:00+08:00',
  'expires_at': expiresAt,
  'paid_at': paidAt,
  'ready_at': readyAt,
  'pickup_at': pickupAt,
};

Map<String, dynamic> paidOrderJson({String? readyAt}) => orderJson(
  status: 'paid',
  paidAt: '2026-11-30T09:01:10+08:00',
  readyAt: readyAt ?? '2026-11-30T09:31:10+08:00',
);

Map<String, dynamic> createdOrderJson({
  String expiresAt = '2099-01-01T09:15:00+08:00',
}) => {
  'data': orderJson(expiresAt: expiresAt),
  'payment': {
    'approve_url': approveUrl,
    'return_url': returnUrl,
    'cancel_url': cancelUrl,
  },
};

CreatedOrder createdOrderOf({String expiresAt = '2099-01-01T09:15:00+08:00'}) =>
    CreatedOrder.fromJson(createdOrderJson(expiresAt: expiresAt));

Order paidOrderOf({String? readyAt}) =>
    Order.fromJson(paidOrderJson(readyAt: readyAt));

/// A repository whose every call can be replaced by a test. The defaults are
/// the happy path. Calls are logged as `quote`, `create`, `capture:ID`,
/// `cancel:ID`.
class FakeCheckoutRepository implements CheckoutRepository {
  FakeCheckoutRepository({
    Future<Quote> Function(CartState cart)? onQuote,
    Future<CreatedOrder> Function(CartState cart)? onCreate,
    Future<Order> Function(int id)? onCapture,
    Future<Order> Function(int id)? onCancel,
  }) : onQuote = onQuote ?? ((_) async => quoteOf()),
       onCreate = onCreate ?? ((_) async => createdOrderOf()),
       onCapture = onCapture ?? ((_) async => paidOrderOf()),
       onCancel = onCancel ?? ((_) async => Order.fromJson(orderJson()));

  Future<Quote> Function(CartState cart) onQuote;
  Future<CreatedOrder> Function(CartState cart) onCreate;
  Future<Order> Function(int id) onCapture;
  Future<Order> Function(int id) onCancel;
  final List<String> calls = [];

  /// The `pickupAt` of each create call (null = ASAP).
  final List<DateTime?> pickups = [];

  int count(String call) => calls.where((c) => c == call).length;

  @override
  Future<Quote> quote(CartState cart) {
    calls.add('quote');
    return onQuote(cart);
  }

  @override
  Future<CreatedOrder> createOrder(CartState cart, {DateTime? pickupAt}) {
    calls.add('create');
    pickups.add(pickupAt);
    return onCreate(cart);
  }

  @override
  Future<Order> capture(int orderId) {
    calls.add('capture:$orderId');
    return onCapture(orderId);
  }

  @override
  Future<Order> cancel(int orderId) {
    calls.add('cancel:$orderId');
    return onCancel(orderId);
  }
}

/// The fake PayPal page's browsing history: [depth] pages behind the current
/// one; [backs] counts the steps taken back.
class FakePayPalHistory {
  FakePayPalHistory({this.depth = 0});

  int depth;
  int backs = 0;
}

/// Stands in for the PayPal page. Its buttons navigate like PayPal would:
/// approve goes to the return_url (with PayPal's extra params), cancel to
/// the cancel_url. "Fail to load" reports a main-page load error; [history]
/// answers the page's step back.
PaymentWebViewBuilder fakePayPal({
  String returnTo = returnUrl,
  String cancelTo = cancelUrl,
  FakePayPalHistory? history,
}) =>
    (PaymentWebViewSpec spec) {
      spec.controls.goBack = () async {
        if (history == null || history.depth == 0) return false;
        history.depth--;
        history.backs++;
        return true;
      };
      return Column(
        children: [
          Text('Fake PayPal ${spec.approveUrl}'),
          TextButton(
            onPressed: () =>
                spec.allowNavigation('$returnTo&token=T1&PayerID=P1'),
            child: const Text('Approve at PayPal'),
          ),
          TextButton(
            onPressed: () => spec.allowNavigation(cancelTo),
            child: const Text('Cancel at PayPal'),
          ),
          TextButton(
            onPressed: spec.onLoadError,
            child: const Text('Fail to load'),
          ),
        ],
      );
    };
