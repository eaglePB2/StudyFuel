import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_delta.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_delta_line.dart';

/// The range's average rating, how it compares, and the all-time figure.
class SalesRatingCard extends StatelessWidget {
  const SalesRatingCard({required this.data, required this.range, super.key});

  final SalesDashboard data;
  final SalesRange range;

  @override
  Widget build(BuildContext context) {
    final r = data.rating;
    final all = data.allTime;
    final delta = r.previousCount > 0
        ? ratingDelta(r.average, r.previousAverage, range.previousLabel)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SfSectionHeader(title: 'Rating'),
        SfRatingSummary(
          average: r.average,
          count: r.count,
          emptyText: 'No ratings in this period',
          delta: delta == null
              ? null
              : SalesDeltaLine(kind: delta.kind, text: delta.text),
          footer: all.average == null
              ? 'No ratings yet'
              : 'All time ${all.average!.toStringAsFixed(1)} (${all.count})',
        ),
      ],
    );
  }
}
