/// When and why an admin refunded an order (`refund` on a student order).
/// Lenient on purpose: this is a notice, so bad data must never fail the page.
class OrderRefund {
  const OrderRefund({this.at, this.reason = ''});

  factory OrderRefund.fromJson(Object? json) {
    if (json is! Map) return const OrderRefund();
    final at = json['at'];
    final reason = json['reason'];
    return OrderRefund(
      at: at is String ? DateTime.tryParse(at) : null,
      reason: reason is String ? reason : '',
    );
  }

  /// Null-tolerant: a missing or null `refund` is no refund.
  static OrderRefund? maybe(Object? json) =>
      json == null ? null : OrderRefund.fromJson(json);

  /// Null when the API sent a missing or unreadable time.
  final DateTime? at;
  final String reason;
}
