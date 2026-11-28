import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

String _title(String s) => s[0].toUpperCase() + s.substring(1);

WidgetbookComponent sfButtonComponent() {
  final cases = <WidgetbookUseCase>[];
  for (final variant in SfButtonVariant.values) {
    for (final state in ['enabled', 'loading', 'disabled']) {
      cases.add(
        WidgetbookUseCase(
          name: '${_title(variant.name)} ${_title(state)}',
          builder: (context) => Stage(
            child: SfButton(
              label: 'Place order',
              variant: variant,
              isLoading: state == 'loading',
              onPressed: state == 'disabled' ? null : () {},
            ),
          ),
        ),
      );
    }
  }
  cases
    ..add(
      WidgetbookUseCase(
        name: 'With Icon',
        builder: (context) => Stage(
          child: SfButton(
            label: 'Add to cart',
            icon: Icons.add_shopping_cart,
            onPressed: () {},
          ),
        ),
      ),
    )
    ..add(
      WidgetbookUseCase(
        name: 'Full Width',
        builder: (context) => Stage(
          child: SfButton(label: 'Continue', fullWidth: true, onPressed: () {}),
        ),
      ),
    )
    ..add(
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfButton(
            label: context.knobs.string(
              label: 'Label',
              initialValue: 'Place order',
            ),
            variant: context.knobs.object.dropdown<SfButtonVariant>(
              label: 'Variant',
              options: SfButtonVariant.values,
              labelBuilder: (v) => v.name,
            ),
            isLoading: context.knobs.boolean(label: 'Loading'),
            fullWidth: context.knobs.boolean(label: 'Full width'),
            icon: context.knobs.boolean(label: 'Icon') ? Icons.lock : null,
            onPressed:
                context.knobs.boolean(label: 'Enabled', initialValue: true)
                ? () {}
                : null,
          ),
        ),
      ),
    );
  return WidgetbookComponent(name: 'Sf Button', useCases: cases);
}
