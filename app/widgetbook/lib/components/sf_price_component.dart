import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfPriceComponent() {
  return WidgetbookComponent(
    name: 'Sf Price',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => const Stage(child: SfPrice(sen: 650)),
      ),
      WidgetbookUseCase(
        name: 'Discounted',
        builder: (context) =>
            const Stage(child: SfPrice(sen: 590, originalSen: 720)),
      ),
      WidgetbookUseCase(
        name: 'Large Style',
        builder: (context) => Stage(
          child: SfPrice(
            sen: 1550,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Tabular Alignment',
        builder: (context) => const Stage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              SfPrice(sen: 1111),
              SfPrice(sen: 8888),
              SfPrice(sen: 100),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfPrice(
            sen: context.knobs.int.slider(
              label: 'Price (sen)',
              initialValue: 650,
              min: 0,
              max: 10000,
            ),
            originalSen: context.knobs.boolean(label: 'Original price')
                ? 1200
                : null,
          ),
        ),
      ),
    ],
  );
}
