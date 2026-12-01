import 'package:studyfuel/features/orders/order_pickup_panel.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent orderPickupPanelComponent() {
  return WidgetbookComponent(
    name: 'Order Pickup Panel',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => const Stage(
          scroll: true,
          child: OrderPickupPanel(
            orderCode: 'SF-7K3Q9P',
            pickupToken: 'q3JxSampleToken',
          ),
        ),
      ),
    ],
  );
}
