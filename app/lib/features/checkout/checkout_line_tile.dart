import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/checkout/checkout_messages.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

/// One line of the invoice summary. A line with a problem says what is wrong
/// and offers the fix right there: Remove, or "Set to {stock}".
class CheckoutLineTile extends StatelessWidget {
  const CheckoutLineTile({
    required this.line,
    required this.name,
    required this.unitPriceSen,
    required this.priceUpdated,
    required this.onRemove,
    required this.onSetToStock,
    super.key,
  });

  final QuoteLine line;

  /// The quote has no name for an unavailable food; the cart's is used.
  final String name;
  final int unitPriceSen;
  final bool priceUpdated;
  final VoidCallback onRemove;
  final VoidCallback onSetToStock;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final problem = line.problem;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SfSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(name, style: text.titleMedium)),
              const SizedBox(width: SfSpacing.md),
              if (problem == null) SfPrice(sen: line.lineTotalSen),
            ],
          ),
          const SizedBox(height: SfSpacing.xs),
          Text(
            '${line.quantity} × ${SfPrice.format(unitPriceSen)}',
            style: SfText.tabular(
              text.bodyMedium?.copyWith(color: context.sf.textSecondary),
            ),
          ),
          if (priceUpdated) ...[
            const SizedBox(height: SfSpacing.xs),
            const _PriceUpdated(),
          ],
          if (problem != null) ...[
            const SizedBox(height: SfSpacing.sm),
            _Problem(label: CheckoutMessages.problem(line)),
            Wrap(
              spacing: SfSpacing.sm,
              children: [
                if (problem == LineProblem.insufficientStock && line.stock > 0)
                  OutlinedButton(
                    onPressed: onSetToStock,
                    child: Text('Set to ${line.stock}'),
                  ),
                Tooltip(
                  message: 'Remove $name',
                  child: OutlinedButton(
                    onPressed: onRemove,
                    child: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PriceUpdated extends StatelessWidget {
  const _PriceUpdated();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(Icons.info_outline, size: 16, color: scheme.primary),
        ),
        const SizedBox(width: SfSpacing.xs),
        Text(
          'Price updated',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: scheme.primary),
        ),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SfSpacing.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(Icons.error_outline, size: 18, color: scheme.error),
          ),
          const SizedBox(width: SfSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: scheme.error),
          ),
        ],
      ),
    );
  }
}
