import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfSearchBarComponent() {
  return WidgetbookComponent(
    name: 'Sf Search Bar',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => const Stage(child: SfSearchBar()),
      ),
      WidgetbookUseCase(
        name: 'Custom Hint',
        builder: (context) => Stage(
          child: SfSearchBar(
            hintText: context.knobs.string(
              label: 'Hint',
              initialValue: 'Search Sample Noodle Bar',
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Read Only Tap Target',
        builder: (context) =>
            Stage(child: SfSearchBar(readOnly: true, onTap: () {})),
      ),
    ],
  );
}
