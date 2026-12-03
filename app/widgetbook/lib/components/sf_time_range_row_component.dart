import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfTimeRangeRowComponent() {
  return WidgetbookComponent(
    name: 'Sf Time Range Row',
    useCases: [
      WidgetbookUseCase(
        name: 'Opens And Closes',
        builder: (context) => Stage(
          child: SfTimeRangeRow(
            fromLabel: 'Opens',
            toLabel: 'Closes',
            from: '08:00',
            to: '17:00',
            semanticPrefix: 'Monday',
            onTapFrom: () {},
            onTapTo: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Break',
        builder: (context) => Stage(
          child: SfTimeRangeRow(
            fromLabel: 'Break starts',
            toLabel: 'Break ends',
            from: '13:00',
            to: '14:00',
            semanticPrefix: 'Monday',
            onTapFrom: () {},
            onTapTo: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Error',
        builder: (context) => Stage(
          child: SfTimeRangeRow(
            fromLabel: 'Opens',
            toLabel: 'Closes',
            from: '18:00',
            to: '17:00',
            errorText: 'Opens must be before closes.',
            onTapFrom: () {},
            onTapTo: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfTimeRangeRow(
            fromLabel: context.knobs.string(
              label: 'From label',
              initialValue: 'Opens',
            ),
            toLabel: context.knobs.string(
              label: 'To label',
              initialValue: 'Closes',
            ),
            from: context.knobs.string(label: 'From', initialValue: '08:00'),
            to: context.knobs.string(label: 'To', initialValue: '17:00'),
            errorText: context.knobs.stringOrNull(
              label: 'Error',
              initialValue: null,
            ),
            onTapFrom: () {},
            onTapTo: () {},
          ),
        ),
      ),
    ],
  );
}
