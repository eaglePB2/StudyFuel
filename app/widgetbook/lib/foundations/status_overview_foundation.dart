import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _StatusPage extends StatelessWidget {
  const _StatusPage();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final base = DemoData.orders.first;
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status overview', style: t.headlineSmall),
          const SizedBox(height: SfSpacing.xs),
          Text('Green means your food is ready.', style: t.bodyLarge),
          const StageLabel('All five statuses'),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.sm,
            children: [
              for (final s in OrderStatus.values) SfStatusBadge(status: s),
            ],
          ),
          const StageLabel('On an order card'),
          for (final s in OrderStatus.values)
            Padding(
              padding: const EdgeInsets.only(bottom: SfSpacing.md),
              child: SfOrderCard(
                orderCode: base.code,
                merchantName: base.merchantName,
                itemsSummary: base.itemsSummary,
                totalSen: base.totalSen,
                status: s,
                timeLabel: base.timeLabel,
              ),
            ),
        ],
      ),
    );
  }
}

WidgetbookComponent statusOverviewFoundation() {
  return WidgetbookComponent(
    name: 'Status Overview',
    useCases: [
      WidgetbookUseCase(
        name: 'All Statuses',
        builder: (context) => const _StatusPage(),
      ),
    ],
  );
}
