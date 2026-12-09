import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Order status pill: status fill + on-colour, with an icon AND a text label
/// so colour is never the only signal.
class SfStatusBadge extends StatelessWidget {
  const SfStatusBadge({required this.status, super.key});

  final OrderStatus status;

  /// Icon used for each status.
  static IconData iconFor(OrderStatus s) => switch (s) {
    OrderStatus.paid => Icons.schedule,
    OrderStatus.preparing => Icons.restaurant,
    OrderStatus.ready => Icons.check_circle,
    OrderStatus.collected => Icons.shopping_bag,
    OrderStatus.cancelled => Icons.cancel,
    OrderStatus.refunded => Icons.undo,
  };

  @override
  Widget build(BuildContext context) {
    final colors = status.colors(context.sf);
    return Semantics(
      label: 'Order status: ${status.label}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: SfRadius.fullAll,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SfSpacing.md,
            vertical: SfSpacing.xs + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconFor(status), size: SfSizes.iconSm, color: colors.fg),
              const SizedBox(width: SfSpacing.xs + 2),
              Flexible(
                child: Text(
                  status.label,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: colors.fg, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
