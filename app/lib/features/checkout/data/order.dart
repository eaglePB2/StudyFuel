import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/data/order_refund.dart';

class OrderItem {
  const OrderItem({
    this.id,
    this.rating,
    required this.foodId,
    required this.name,
    required this.unitPriceSen,
    required this.quantity,
    required this.lineTotalSen,
  });

  factory OrderItem.fromJson(Object? json) {
    final m = asMap(json, 'order item');
    return OrderItem(
      id: m.opt<num>('id')?.toInt(),
      rating: m['rating'] == null ? null : ItemRating.fromJson(m['rating']),
      foodId: m.req<num>('food_id').toInt(),
      name: m.req<String>('name'),
      unitPriceSen: m.req<int>('unit_price_sen'),
      quantity: m.req<int>('quantity'),
      lineTotalSen: m.req<int>('line_total_sen'),
    );
  }

  /// Order item id; needed to rate. Null in P4 (checkout) responses.
  final int? id;

  /// The student's rating of this line; null until rated.
  final ItemRating? rating;
  final int foodId;
  final String name;
  final int unitPriceSen;
  final int quantity;
  final int lineTotalSen;
}

/// Actual time of each lifecycle step; null for steps not reached.
class StatusTimes {
  const StatusTimes({this.paid, this.preparing, this.ready, this.collected});

  factory StatusTimes.fromJson(Object? json) {
    final m = asMap(json, 'status_times');
    return StatusTimes(
      paid: m.optTime('paid'),
      preparing: m.optTime('preparing'),
      ready: m.optTime('ready'),
      collected: m.optTime('collected'),
    );
  }

  final DateTime? paid;
  final DateTime? preparing;
  final DateTime? ready;
  final DateTime? collected;
}

class Order {
  const Order({
    this.pickupToken,
    this.statusTimes = const StatusTimes(),
    this.canRate = false,
    this.refund,
    required this.id,
    required this.code,
    required this.status,
    required this.merchantName,
    required this.items,
    required this.totalSen,
    required this.expiresAt,
    required this.paidAt,
    required this.readyAt,
    this.pickupAt,
  });

  factory Order.fromJson(Object? json) {
    final m = asMap(json, 'order');
    return Order(
      pickupToken: m.opt<String>('pickup_token'),
      statusTimes: m['status_times'] == null
          ? const StatusTimes()
          : StatusTimes.fromJson(m['status_times']),
      canRate: m.opt<bool>('can_rate') ?? false,
      refund: OrderRefund.maybe(m['refund']),
      id: m.req<num>('id').toInt(),
      code: m.req<String>('code'),
      status: m.req<String>('status'),
      merchantName: m.obj('merchant').req<String>('name'),
      items: m.list('items', OrderItem.fromJson),
      totalSen: m.req<int>('total_sen'),
      expiresAt: DateTime.parse(m.req<String>('expires_at')),
      paidAt: _time(m.opt<String>('paid_at')),
      readyAt: _time(m.opt<String>('ready_at')),
      pickupAt: _time(m.opt<String>('pickup_at')),
    );
  }

  static DateTime? _time(String? iso) =>
      iso == null ? null : DateTime.parse(iso);

  /// Present only while the order is active (P5 detail); the QR carries it.
  final String? pickupToken;
  final StatusTimes statusTimes;

  /// True once the order is collected.
  final bool canRate;

  /// Set once an admin has refunded the order (status `refunded`).
  final OrderRefund? refund;

  final int id;

  /// What the student and the stall read out, e.g. `SF-7K3Q9P`.
  final String code;
  final String status;
  final String merchantName;
  final List<OrderItem> items;
  final int totalSen;
  final DateTime expiresAt;
  final DateTime? paidAt;

  /// `paid_at + prep_minutes`; null until paid.
  final DateTime? readyAt;

  /// The chosen pickup slot; null for an ASAP order.
  final DateTime? pickupAt;

  /// Null for unpaid statuses, which are never displayed.
  OrderStatus? get orderStatus => OrderStatus.tryParseFulfilment(status);

  /// Paid and not yet collected: the detail screen keeps polling.
  bool get isActive => orderStatus?.isActive ?? false;
}

/// The gateway side of a new order. The app opens [approveUrl] and only
/// watches for [returnUrl] / [cancelUrl]; it never builds them.
class PaymentSession {
  const PaymentSession({
    required this.approveUrl,
    required this.returnUrl,
    required this.cancelUrl,
  });

  factory PaymentSession.fromJson(Object? json) {
    final m = asMap(json, 'payment');
    return PaymentSession(
      approveUrl: m.req<String>('approve_url'),
      returnUrl: m.req<String>('return_url'),
      cancelUrl: m.req<String>('cancel_url'),
    );
  }

  final String approveUrl;
  final String returnUrl;
  final String cancelUrl;
}

/// Response of `POST /orders`.
class CreatedOrder {
  const CreatedOrder({required this.order, required this.payment});

  factory CreatedOrder.fromJson(Object? json) {
    final m = asMap(json, 'response');
    return CreatedOrder(
      order: Order.fromJson(m['data']),
      payment: PaymentSession.fromJson(m['payment']),
    );
  }

  final Order order;
  final PaymentSession payment;
}
