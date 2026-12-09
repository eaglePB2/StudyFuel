import 'package:studyfuel/core/tokens/sf_colors.dart';

/// Order lifecycle states. Identical for student and merchant roles.
enum OrderStatus {
  paid('Order received'),
  preparing('Preparing'),
  ready('Ready'),
  collected('Collected'),
  cancelled('Cancelled'),
  refunded('Refunded');

  const OrderStatus(this.label);

  /// Human-readable label.
  final String label;

  /// Paid and not yet collected: the order is still moving.
  bool get isActive =>
      this == OrderStatus.paid ||
      this == OrderStatus.preparing ||
      this == OrderStatus.ready;

  /// A paid-flow state a student may see; `cancelled` never reaches the orders
  /// screens (unpaid orders are never displayed).
  bool get isFulfilment => this != OrderStatus.cancelled;

  /// Fill + on-colour pair for this status.
  SfStatusColor colors(SfColors c) => switch (this) {
    OrderStatus.paid => c.pending,
    OrderStatus.preparing => c.preparing,
    OrderStatus.ready => c.ready,
    OrderStatus.collected => c.collected,
    OrderStatus.cancelled => c.cancelled,
    // shortcut: shares the neutral grey of `collected` (icon + label tell them apart), add a token if design wants a distinct hue.
    OrderStatus.refunded => c.collected,
  };

  /// Parses a server value; null for unknown and unpaid values
  /// (`pending_payment`, `expired`, `failed`), which are never displayed.
  static OrderStatus? tryParse(String? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }

  /// [tryParse] limited to [isFulfilment]; null for every unpaid status
  /// (`pending_payment`, `expired`, `cancelled`, `failed`).
  static OrderStatus? tryParseFulfilment(String? value) {
    final s = tryParse(value);
    return s != null && s.isFulfilment ? s : null;
  }
}
