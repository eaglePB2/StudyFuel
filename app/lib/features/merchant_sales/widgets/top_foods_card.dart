import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';

/// Up to five best sellers: rank, name, quantity and revenue.
class TopFoodsCard extends StatelessWidget {
  const TopFoodsCard({required this.foods, super.key});

  final List<TopFood> foods;

  @override
  Widget build(BuildContext context) {
    if (foods.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SfSectionHeader(title: 'Top foods'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SfSpacing.lg,
              vertical: SfSpacing.sm,
            ),
            child: Column(
              children: [
                for (var i = 0; i < foods.length; i++)
                  _Row(rank: i + 1, food: foods[i]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.food});

  final int rank;
  final TopFood food;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.sf.textSecondary);
    final revenue = SfPrice.format(food.revenueSen, grouped: true);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SfSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Text('$rank', style: SfText.tabular(text.titleMedium)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: text.bodyLarge),
                  Text('${food.quantity} sold', style: muted),
                  if (food.isDeleted) Text('Removed from menu', style: muted),
                ],
              ),
            ),
            const SizedBox(width: SfSpacing.sm),
            Text(
              revenue,
              style: SfText.tabular(
                text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
