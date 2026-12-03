import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_delta.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_delta_line.dart';

/// Revenue, Orders, Average order and Items sold, two by two.
class SalesStatGrid extends StatelessWidget {
  const SalesStatGrid({required this.data, required this.range, super.key});

  final SalesDashboard data;
  final SalesRange range;

  Widget _tile(String label, String value, SalesDelta? delta) => SfStatTile(
    label: label,
    value: value,
    delta: delta == null
        ? null
        : SalesDeltaLine(
            kind: delta.kind,
            text: delta.text(range.previousLabel),
          ),
  );

  SalesDelta _delta(SalesStat s) => SalesDelta.of(s.now, s.before);

  @override
  Widget build(BuildContext context) {
    final avg = data.averageOrder.current;
    final tiles = [
      _tile(
        'Revenue',
        SfPrice.format(data.revenue.now, grouped: true),
        _delta(data.revenue),
      ),
      _tile('Orders', '${data.orders.now}', _delta(data.orders)),
      _tile(
        'Average order',
        avg == null ? '—' : SfPrice.format(avg, grouped: true),
        nullableDelta(avg, data.averageOrder.previous),
      ),
      _tile('Items sold', '${data.itemsSold.now}', _delta(data.itemsSold)),
    ];
    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: SfSpacing.sm),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      children: [
        row(tiles[0], tiles[1]),
        const SizedBox(height: SfSpacing.sm),
        row(tiles[2], tiles[3]),
      ],
    );
  }
}
