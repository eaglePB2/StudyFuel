import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/orders/data/order_refund.dart';

/// A row of the orders list. Only paid-or-later orders are listed, so an
/// unpaid or unknown status is a contract break (the repository drops such rows).
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.code,
    required this.status,
    required this.merchantId,
    required this.merchantName,
    required this.itemsSummary,
    required this.itemCount,
    required this.totalSen,
    required this.paidAt,
    required this.readyAt,
    required this.collectedAt,
    this.pickupAt,
    this.refund,
  });

  factory OrderSummary.fromJson(Object? json) {
    final m = asMap(json, 'order');
    final merchant = m.obj('merchant');
    final status = OrderStatus.tryParseFulfilment(m.req<String>('status'));
    if (status == null) throw const FormatException('unknown order status');
    return OrderSummary(
      id: m.req<num>('id').toInt(),
      code: m.req<String>('code'),
      status: status,
      merchantId: merchant.req<num>('id').toInt(),
      merchantName: merchant.req<String>('name'),
      itemsSummary: m.req<String>('items_summary'),
      itemCount: m.req<int>('item_count'),
      totalSen: m.req<int>('total_sen'),
      paidAt: m.optTime('paid_at'),
      readyAt: m.optTime('ready_at'),
      collectedAt: m.optTime('collected_at'),
      pickupAt: m.optTime('pickup_at'),
      refund: OrderRefund.maybe(m['refund']),
    );
  }

  final int id;
  final String code;
  final OrderStatus status;
  final int merchantId;
  final String merchantName;
  final String itemsSummary;
  final int itemCount;
  final int totalSen;
  final DateTime? paidAt;

  /// The estimate (`paid_at + prep_minutes`).
  final DateTime? readyAt;
  final DateTime? collectedAt;

  /// The chosen pickup slot; null for an ASAP order.
  final DateTime? pickupAt;
  final OrderRefund? refund;
}
