import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/sales_chart_data.dart';

/// Revenue bars: hourly for Today, daily for 7 and 30 days.
class SalesChartCard extends StatelessWidget {
  const SalesChartCard({required this.data, required this.range, super.key});

  final SalesDashboard data;
  final SalesRange range;

  @override
  Widget build(BuildContext context) {
    final chart = salesChart(data.points, range);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SfSectionHeader(
          title: range.isHourly ? 'Revenue by hour' : 'Revenue by day',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(SfSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SfBarChart(bars: chart.bars, summary: chart.summary),
                const SizedBox(height: SfSpacing.sm),
                ExcludeSemantics(
                  child: Text(
                    'Touch a bar for its revenue and orders.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.sf.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
