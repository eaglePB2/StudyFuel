import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

const _week = [
  SfHoursRow(day: 'Mon', hours: '08:00–17:00', breakHours: 'Break 13:00–14:00'),
  SfHoursRow(day: 'Tue', hours: '08:00–17:00', breakHours: 'Break 13:00–14:00'),
  SfHoursRow(day: 'Wed', hours: '08:00–17:00'),
  SfHoursRow(day: 'Thu', hours: '08:00–17:00'),
  SfHoursRow(day: 'Fri', hours: '08:00–12:00'),
];

WidgetbookComponent sfHoursTableComponent() {
  return WidgetbookComponent(
    name: 'Sf Hours Table',
    useCases: [
      WidgetbookUseCase(
        name: 'With Breaks',
        builder: (context) => const Stage(child: SfHoursTable(rows: _week)),
      ),
      WidgetbookUseCase(
        name: 'Single Day',
        builder: (context) => const Stage(
          child: SfHoursTable(
            rows: [SfHoursRow(day: 'Sat', hours: '09:00–14:00')],
          ),
        ),
      ),
    ],
  );
}
