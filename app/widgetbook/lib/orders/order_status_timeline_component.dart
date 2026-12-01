import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/order_status_timeline.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

final _paid = DateTime.utc(2026, 12, 1, 1, 1);
final _preparing = DateTime.utc(2026, 12, 1, 1, 10);
final _ready = DateTime.utc(2026, 12, 1, 1, 30);
final _collected = DateTime.utc(2026, 12, 1, 1, 40);

StatusTimes _times(OrderStatus s) => StatusTimes(
  paid: _paid,
  preparing: s.index >= OrderStatus.preparing.index ? _preparing : null,
  ready: s.index >= OrderStatus.ready.index ? _ready : null,
  collected: s.index >= OrderStatus.collected.index ? _collected : null,
);

WidgetbookComponent orderStatusTimelineComponent() {
  return WidgetbookComponent(
    name: 'Order Status Timeline',
    useCases: [
      for (final s in OrderStatusTimeline.steps)
        WidgetbookUseCase(
          name: s.label,
          builder: (context) =>
              Stage(child: OrderStatusTimeline(status: s, times: _times(s))),
        ),
    ],
  );
}
