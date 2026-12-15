import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

const _items = [
  (quantity: 2, name: 'Sample Chicken Rice'),
  (quantity: 1, name: 'Sample Iced Tea'),
];

SfPartnerOrderCard _card({
  required OrderStatus status,
  String? action,
  bool loading = false,
  bool highlight = false,
  String? pickup = 'ASAP',
  List<({int quantity, String name})> items = _items,
}) => SfPartnerOrderCard(
  orderCode: 'DEMO-1042',
  customer: 'Aina R.',
  items: items,
  status: status,
  ageLabel: '12 minutes ago',
  semanticLabel: 'Order DEMO 1042, ${status.label}, Aina R.',
  actionLabel: action,
  onAction: () {},
  isActionLoading: loading,
  highlight: highlight,
  pickupLabel: pickup,
);

WidgetbookComponent sfPartnerOrderCardComponent() {
  return WidgetbookComponent(
    name: 'Sf Partner Order Card',
    useCases: [
      WidgetbookUseCase(
        name: 'Paid',
        builder: (context) => Stage(
          child: _card(status: OrderStatus.paid, action: 'Start preparing'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Slotted Pickup',
        builder: (context) => Stage(
          child: _card(
            status: OrderStatus.paid,
            action: 'Start preparing',
            pickup: 'Pickup 12:30',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Preparing',
        builder: (context) => Stage(
          child: _card(status: OrderStatus.preparing, action: 'Mark ready'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Ready',
        builder: (context) => Stage(
          child: _card(status: OrderStatus.ready, action: 'Hand over'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Action Loading',
        builder: (context) => Stage(
          child: _card(
            status: OrderStatus.paid,
            action: 'Start preparing',
            loading: true,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'New Order Highlight',
        builder: (context) => Stage(
          child: _card(
            status: OrderStatus.paid,
            action: 'Start preparing',
            highlight: true,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Many Long Items',
        builder: (context) => Stage(
          scroll: true,
          child: _card(
            status: OrderStatus.preparing,
            action: 'Mark ready',
            items: const [
              (
                quantity: 12,
                name: 'Sample Extra Large Iced Tea with Lemon and Mint',
              ),
              (quantity: 8, name: 'Sample Fried Noodles with Egg'),
              (quantity: 5, name: 'Sample Chicken Rice, no cucumber'),
              (quantity: 3, name: 'Sample Dessert'),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Action',
        builder: (context) => Stage(child: _card(status: OrderStatus.paid)),
      ),
    ],
  );
}
