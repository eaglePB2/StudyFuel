import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfRatingBadgeComponent() {
  return WidgetbookComponent(
    name: 'Sf Rating Badge',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) =>
            const Stage(child: SfRatingBadge(average: 4.5, count: 12)),
      ),
      WidgetbookUseCase(
        name: 'Single Rating',
        builder: (context) =>
            const Stage(child: SfRatingBadge(average: 5, count: 1)),
      ),
      WidgetbookUseCase(
        name: 'Many Ratings',
        builder: (context) =>
            const Stage(child: SfRatingBadge(average: 3.8, count: 12345)),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfRatingBadge(
            average: context.knobs.double.slider(
              label: 'Average',
              initialValue: 4.5,
              min: 1,
              max: 5,
              divisions: 40,
            ),
            count: context.knobs.int.slider(
              label: 'Count',
              initialValue: 12,
              min: 1,
              max: 500,
            ),
          ),
        ),
      ),
    ],
  );
}
