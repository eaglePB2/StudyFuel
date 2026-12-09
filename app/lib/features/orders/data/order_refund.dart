import 'package:studyfuel/features/browse/data/json_read.dart';

/// When and why an admin refunded an order (`refund` on a student order).
class OrderRefund {
  const OrderRefund({required this.at, required this.reason});

  factory OrderRefund.fromJson(Object? json) {
    final m = asMap(json, 'refund');
    return OrderRefund(
      at: DateTime.parse(m.req<String>('at')),
      reason: m.opt<String>('reason') ?? '',
    );
  }

  /// Null-tolerant: a missing or null `refund` is no refund.
  static OrderRefund? maybe(Object? json) =>
      json == null ? null : OrderRefund.fromJson(json);

  final DateTime at;
  final String reason;
}
