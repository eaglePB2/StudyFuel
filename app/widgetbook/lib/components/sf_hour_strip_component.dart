import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

const _lunch = [
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  2,
  18,
  25,
  14,
  30,
  61,
  40,
  9,
  6,
  4,
  3,
  2,
  0,
  0,
  0,
  0,
  0,
];

WidgetbookComponent sfHourStripComponent() {
  return WidgetbookComponent(
    name: 'Sf Hour Strip',
    useCases: [
      WidgetbookUseCase(
        name: 'Lunch Peak',
        builder: (context) => const Stage(
          child: SfHourStrip(
            counts: _lunch,
            highlight: 12,
            label: 'Busiest 12:00–13:00',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Highlight',
        builder: (context) => const Stage(
          child: SfHourStrip(counts: _lunch, label: 'Orders by hour'),
        ),
      ),
      WidgetbookUseCase(
        name: 'All Zero',
        builder: (context) => Stage(
          child: SfHourStrip(
            counts: List.filled(24, 0),
            label: 'Orders by hour',
          ),
        ),
      ),
    ],
  );
}
