import 'package:studyfuel/features/browse/data/json_read.dart';

class OrderItem {
  const OrderItem({
    required this.foodId,
    required this.name,
    required this.unitPriceSen,
    required this.quantity,
    required this.lineTotalSen,
  });

  factory OrderItem.fromJson(Object? json) {
    final m = asMap(json, 'order item');
    return OrderItem(
      foodId: m.req<num>('food_id').toInt(),
      name: m.req<String>('name'),
      unitPriceSen: m.req<int>('unit_price_sen'),
      quantity: m.req<int>('quantity'),
      lineTotalSen: m.req<int>('line_total_sen'),
    );
  }

  final int foodId;
  final String name;
  final int unitPriceSen;
  final int quantity;
  final int lineTotalSen;
}

class Order {
  const Order({
    required this.id,
    required this.code,
    required this.status,
    required this.merchantName,
    required this.items,
    required this.totalSen,
    required this.expiresAt,
    required this.paidAt,
    required this.readyAt,
  });

  factory Order.fromJson(Object? json) {
    final m = asMap(json, 'order');
    return Order(
      id: m.req<num>('id').toInt(),
      code: m.req<String>('code'),
      status: m.req<String>('status'),
      merchantName: m.obj('merchant').req<String>('name'),
      items: m.list('items', OrderItem.fromJson),
      totalSen: m.req<int>('total_sen'),
      expiresAt: DateTime.parse(m.req<String>('expires_at')),
      paidAt: _time(m.opt<String>('paid_at')),
      readyAt: _time(m.opt<String>('ready_at')),
    );
  }

  static DateTime? _time(String? iso) =>
      iso == null ? null : DateTime.parse(iso);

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
