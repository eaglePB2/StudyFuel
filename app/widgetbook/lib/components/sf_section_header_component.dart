import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfSectionHeaderComponent() {
  return WidgetbookComponent(
    name: 'Sf Section Header',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) =>
            const Stage(child: SfSectionHeader(title: 'Our partners')),
      ),
      WidgetbookUseCase(
        name: 'Long Title',
        builder: (context) => const Stage(
          child: SfSectionHeader(
            title: 'A deliberately long section heading that wraps',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfSectionHeader(
            title: context.knobs.string(
              label: 'Title',
              initialValue: 'Popular foods',
            ),
          ),
        ),
      ),
    ],
  );
}
