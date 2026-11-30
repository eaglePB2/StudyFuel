import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

SfOrderCard _card({
  required OrderStatus status,
  String? merchantName,
  String? itemsSummary,
}) {
  final base = DemoData.orders.first;
  return SfOrderCard(
    orderCode: base.code,
    merchantName: merchantName ?? base.merchantName,
    itemsSummary: itemsSummary ?? base.itemsSummary,
    totalSen: base.totalSen,
    status: status,
    timeLabel: base.timeLabel,
    onTap: () {},
  );
}

WidgetbookComponent sfOrderCardComponent() {
  return WidgetbookComponent(
    name: 'Sf Order Card',
    useCases: [
      for (final s in OrderStatus.values)
        WidgetbookUseCase(
          name: s.label,
          builder: (context) => Stage(child: _card(status: s)),
        ),
      WidgetbookUseCase(
        name: 'Long Name Overflow',
        builder: (context) => Stage(
          child: _card(
            status: OrderStatus.ready,
            merchantName: DemoData.longMerchantName,
            itemsSummary:
                '12x Sample Extra Large Iced Tea with Lemon, 8x Sample Fried '
                'Noodles, 5x Sample Chicken Rice, 3x Sample Dessert',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Order List',
        builder: (context) => Stage(
          scroll: true,
          center: false,
          child: Column(
            spacing: 12,
            children: [
              for (final o in DemoData.orders)
                SfOrderCard(
                  orderCode: o.code,
                  merchantName: o.merchantName,
                  itemsSummary: o.itemsSummary,
                  totalSen: o.totalSen,
                  status: o.status,
                  timeLabel: o.timeLabel,
                  onTap: () {},
                ),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: _card(
            status: context.knobs.object.dropdown<OrderStatus>(
              label: 'Status',
              options: OrderStatus.values,
              initialOption: OrderStatus.ready,
              labelBuilder: (s) => s.label,
            ),
            merchantName: context.knobs.string(
              label: 'Merchant',
              initialValue: DemoData.orders.first.merchantName,
            ),
          ),
        ),
      ),
    ],
  );
}
