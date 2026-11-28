import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/demo/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

SfFoodCard _card(DemoFood f, {bool add = false, String? name}) => SfFoodCard(
  name: name ?? f.name,
  priceSen: f.priceSen,
  originalPriceSen: f.originalPriceSen,
  merchantName: f.merchantName,
  tag: f.tag,
  onTap: () {},
  onAdd: add ? () {} : null,
);

WidgetbookComponent sfFoodCardComponent() {
  final plain = DemoData.foods[0];
  final discount = DemoData.foods[1];
  final long = DemoData.foods[2];
  return WidgetbookComponent(
    name: 'Sf Food Card',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => Stage(child: _card(plain)),
      ),
      WidgetbookUseCase(
        name: 'With Add Button',
        builder: (context) => Stage(child: _card(plain, add: true)),
      ),
      WidgetbookUseCase(
        name: 'Discounted',
        builder: (context) => Stage(child: _card(discount, add: true)),
      ),
      WidgetbookUseCase(
        name: 'Long Name Overflow',
        builder: (context) => Stage(
          child: _card(
            long,
            add: true,
            name: 'Sample Extra Large Iced Tea with Lemon and Honey Deluxe',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfFoodCard(
            name: context.knobs.string(label: 'Name', initialValue: plain.name),
            priceSen: context.knobs.int.slider(
              label: 'Price (sen)',
              initialValue: 650,
              min: 50,
              max: 5000,
            ),
            merchantName: plain.merchantName,
            tag: plain.tag,
            onAdd: context.knobs.boolean(label: 'Add button') ? () {} : null,
            onTap: () {},
          ),
        ),
      ),
    ],
  );
}
