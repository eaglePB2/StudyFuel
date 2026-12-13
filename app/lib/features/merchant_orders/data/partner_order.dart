import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/checkout/data/order.dart' show StatusTimes;

/// One line of a [PartnerOrder].
class PartnerOrderItem {
  const PartnerOrderItem({required this.name, required this.quantity});

  factory PartnerOrderItem.fromJson(Object? json) {
    final m = asMap(json, 'item');
    return PartnerOrderItem(
      name: m.req<String>('name'),
      quantity: m.req<num>('quantity').toInt(),
    );
  }

  final String name;
  final int quantity;
}

/// The stall's view of an order (docs/api/partner-orders-v1.md). The pickup
/// token is never part of it.
class PartnerOrder {
  const PartnerOrder({
    required this.id,
    required this.code,
    required this.status,
    required this.customer,
    required this.items,
    required this.itemCount,
    required this.totalSen,
    required this.paidAt,
    required this.readyAt,
    required this.statusTimes,
    this.refundedAt,
    this.pickupAt,
  });

  factory PartnerOrder.fromJson(Object? json) {
    final m = asMap(json, 'order');
    final status = OrderStatus.tryParseFulfilment(m.req<String>('status'));
    if (status == null) throw const FormatException('unknown order status');
    return PartnerOrder(
      id: m.req<num>('id').toInt(),
      code: m.req<String>('code'),
      status: status,
      customer: m.req<String>('customer'),
      items: m.list('items', PartnerOrderItem.fromJson),
      itemCount: m.req<num>('item_count').toInt(),
      totalSen: m.req<num>('total_sen').toInt(),
      paidAt: m.optTime('paid_at'),
      readyAt: m.optTime('ready_at'),
      statusTimes: m['status_times'] == null
          ? const StatusTimes()
          : StatusTimes.fromJson(m['status_times']),
      refundedAt: m.optTime('refunded_at'),
      pickupAt: m.optTime('pickup_at'),
    );
  }

  final int id;
  final String code;
  final OrderStatus status;

  /// "Aina R." (first name and last initial).
  final String customer;
  final List<PartnerOrderItem> items;
  final int itemCount;
  final int totalSen;
  final DateTime? paidAt;

  /// The estimate (`paid_at + prep_minutes`).
  final DateTime? readyAt;
  final StatusTimes statusTimes;

  /// Set for a refunded order (history only).
  final DateTime? refundedAt;

  /// The chosen pickup slot; null for an ASAP order.
  final DateTime? pickupAt;

  /// "2 x Nasi Lemak Ayam, 1 x Teh Tarik".
  String get itemsSummary =>
      items.map((i) => '${i.quantity} x ${i.name}').join(', ');
}
