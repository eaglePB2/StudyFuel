import 'package:studyfuel/core/tokens/sf_colors.dart';

/// Order lifecycle states. Identical for student and merchant roles.
enum OrderStatus {
  pending('Pending'),
  preparing('Preparing'),
  ready('Ready'),
  collected('Collected'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  /// Human-readable label.
  final String label;

  /// Fill + on-colour pair for this status.
  SfStatusColor colors(SfColors c) => switch (this) {
    OrderStatus.pending => c.pending,
    OrderStatus.preparing => c.preparing,
    OrderStatus.ready => c.ready,
    OrderStatus.collected => c.collected,
    OrderStatus.cancelled => c.cancelled,
  };

  /// Parses a server value; returns null when unknown.
  static OrderStatus? tryParse(String? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }
}
