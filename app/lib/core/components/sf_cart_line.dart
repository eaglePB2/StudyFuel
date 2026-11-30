import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_price.dart';
import 'package:studyfuel/core/components/sf_quantity_stepper.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// One cart row: name, unit price, line total, a quantity stepper (0 removes)
/// and an explicit remove button, so removal is not stepper-only.
class SfCartLine extends StatelessWidget {
  const SfCartLine({
    required this.name,
    required this.unitPriceSen,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onRemove,
    this.maxQuantity = 20,
    super.key,
  });

  final String name;
  final int unitPriceSen;
  final int quantity;
  final int maxQuantity;

  /// Called with 0 when the minus button is tapped at 1.
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SfSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(name, style: text.titleMedium),
                ),
              ),
              const SizedBox(width: SfSpacing.md),
              SfPrice(sen: unitPriceSen * quantity),
            ],
          ),
          const SizedBox(height: SfSpacing.xs),
          Text(
            '${SfPrice.format(unitPriceSen)} each',
            style: SfText.tabular(
              text.bodyMedium?.copyWith(color: context.sf.textSecondary),
            ),
          ),
          const SizedBox(height: SfSpacing.sm),
          Row(
            children: [
              SfQuantityStepper(
                value: quantity,
                max: maxQuantity,
                itemLabel: name,
                onChanged: onQuantityChanged,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Remove $name',
                constraints: const BoxConstraints.tightFor(
                  width: SfSizes.minTouchTarget,
                  height: SfSizes.minTouchTarget,
                ),
                icon: const Icon(Icons.delete_outline),
                onPressed: onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
