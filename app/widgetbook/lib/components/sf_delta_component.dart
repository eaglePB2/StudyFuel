import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfDeltaComponent() {
  return WidgetbookComponent(
    name: 'Sf Delta',
    useCases: [
      WidgetbookUseCase(
        name: 'Up',
        builder: (context) => const Stage(
          child: SfDelta(text: '+12% vs yesterday', tone: SfDeltaTone.up),
        ),
      ),
      WidgetbookUseCase(
        name: 'Down',
        builder: (context) => const Stage(
          child: SfDelta(
            text: '-8% vs previous 7 days',
            tone: SfDeltaTone.down,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Flat',
        builder: (context) => const Stage(
          child: SfDelta(text: 'No change', tone: SfDeltaTone.flat),
        ),
      ),
      WidgetbookUseCase(
        name: 'New',
        builder: (context) => const Stage(
          child: SfDelta(text: 'New', tone: SfDeltaTone.fresh),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfDelta(
            text: context.knobs.string(
              label: 'Text',
              initialValue: '+12% vs previous 30 days',
            ),
            tone: context.knobs.object.dropdown(
              label: 'Tone',
              options: SfDeltaTone.values,
              labelBuilder: (t) => t.name,
            ),
          ),
        ),
      ),
    ],
  );
}
