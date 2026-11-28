import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfEmptyStateComponent() {
  return WidgetbookComponent(
    name: 'Sf Empty State',
    useCases: [
      WidgetbookUseCase(
        name: 'With Action',
        builder: (context) => Stage(
          child: SfEmptyState(
            icon: Icons.receipt_long,
            title: 'No orders yet',
            message: 'Orders you place will show up here.',
            actionLabel: 'Browse stalls',
            onAction: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Message Only',
        builder: (context) => const Stage(
          child: SfEmptyState(
            icon: Icons.search_off,
            title: 'No results',
            message: 'Try a different word or clear the filters.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Title Only',
        builder: (context) => const Stage(
          child: SfEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Your cart is empty',
          ),
        ),
      ),
    ],
  );
}
