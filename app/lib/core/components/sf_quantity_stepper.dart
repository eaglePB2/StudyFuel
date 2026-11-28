import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Minus / value / plus control with 48dp targets. The minus button is
/// disabled at [min], plus at [max]; [onChanged] null disables both.
class SfQuantityStepper extends StatelessWidget {
  const SfQuantityStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.itemLabel,
    super.key,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;

  /// Optional item name for screen-reader labels ("Quantity of X").
  final String? itemLabel;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final canDecrease = onChanged != null && value > min;
    final canIncrease = onChanged != null && value < max;
    final style = IconButton.styleFrom(
      fixedSize: const Size.square(SfSizes.minTouchTarget),
      minimumSize: const Size.square(SfSizes.minTouchTarget),
    );
    final what = itemLabel == null ? '' : ' of $itemLabel';
    return Semantics(
      container: true,
      label: 'Quantity$what',
      value: '$value',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            tooltip: 'Decrease quantity$what',
            style: style,
            icon: const Icon(Icons.remove),
            onPressed: canDecrease ? () => onChanged(value - 1) : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: SfSizes.iconLg),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SfSpacing.xs),
              child: ExcludeSemantics(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: SfText.tabular(
                    Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Increase quantity$what',
            style: style,
            icon: const Icon(Icons.add),
            onPressed: canIncrease ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
