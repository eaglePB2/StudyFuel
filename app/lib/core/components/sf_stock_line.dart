import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Stock text: "12 left"; "3 left" plus a Low badge when [low]; "Sold out"
/// at zero. Icon and text, never colour alone.
class SfStockLine extends StatelessWidget {
  const SfStockLine({required this.stock, required this.low, super.key});

  final int stock;

  /// The server's `low_stock` flag (stock at or under its threshold).
  final bool low;

  /// Screen-reader text, e.g. "3 left, low stock".
  static String spoken(int stock, {required bool low}) => stock <= 0
      ? 'sold out'
      : low
      ? '$stock left, low stock'
      : '$stock left';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodyMedium;
    final scheme = Theme.of(context).colorScheme;
    if (stock <= 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block, size: SfSizes.iconSm, color: scheme.error),
          const SizedBox(width: SfSpacing.xs),
          Flexible(
            child: Text('Sold out', style: text?.copyWith(color: scheme.error)),
          ),
        ],
      );
    }
    final pending = context.sf.pending;
    return Wrap(
      spacing: SfSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '$stock left',
          style: text?.copyWith(color: context.sf.textSecondary),
        ),
        if (low)
          DecoratedBox(
            decoration: BoxDecoration(
              color: pending.bg,
              borderRadius: SfRadius.fullAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SfSpacing.sm,
                vertical: 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: pending.fg,
                  ),
                  const SizedBox(width: SfSpacing.xs),
                  Text(
                    'Low',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: pending.fg),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
