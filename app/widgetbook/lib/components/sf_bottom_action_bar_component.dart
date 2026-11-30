import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:widgetbook/widgetbook.dart';

Widget _page(Widget bar) => Material(
  child: Column(
    children: [
      const Expanded(child: Center(child: Text('Page content'))),
      bar,
    ],
  ),
);

WidgetbookComponent sfBottomActionBarComponent() {
  return WidgetbookComponent(
    name: 'Sf Bottom Action Bar',
    useCases: [
      WidgetbookUseCase(
        name: 'Add To Cart',
        builder: (context) => _page(
          SfBottomActionBar(
            child: Row(
              children: [
                SfQuantityStepper(value: 2, min: 1, onChanged: (_) {}),
                const SizedBox(width: 16),
                Expanded(
                  child: SfButton(
                    label: 'Add to cart · RM 17.00',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Checkout',
        builder: (context) => _page(
          SfBottomActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  children: [
                    Expanded(child: Text('Subtotal')),
                    SfPrice(sen: 2450),
                  ],
                ),
                const SizedBox(height: 12),
                SfButton(label: 'Checkout', fullWidth: true, onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Disabled Reason',
        builder: (context) => _page(
          const SfBottomActionBar(
            child: SfButton(
              label: 'Sold out',
              fullWidth: true,
              onPressed: null,
            ),
          ),
        ),
      ),
    ],
  );
}
