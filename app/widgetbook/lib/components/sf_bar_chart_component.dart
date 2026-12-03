import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

List<SfBar> _bars(int n, {String? Function(int i)? label}) => [
  for (var i = 0; i < n; i++)
    SfBar(
      value: ((i * 37) % 11 + 1) * 1000.0,
      label: label?.call(i),
      tooltip:
          'Bar ${i + 1}\nRM ${((i * 37) % 11 + 1) * 10}.00 · ${i % 5} orders',
    ),
];

WidgetbookComponent sfBarChartComponent() {
  return WidgetbookComponent(
    name: 'Sf Bar Chart',
    useCases: [
      WidgetbookUseCase(
        name: 'Hourly 24 Bars',
        builder: (context) => Stage(
          child: SfBarChart(
            bars: _bars(
              24,
              label: (i) => i % 3 == 0 ? i.toString().padLeft(2, '0') : null,
            ),
            summary:
                'Revenue RM 1,845.00 from 214 orders. Best hour 12:00–13:00.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Daily 7 Bars',
        builder: (context) => Stage(
          child: SfBarChart(
            bars: _bars(
              7,
              label: (i) =>
                  const ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'][i],
            ),
            summary: 'Revenue RM 1,845.00 from 214 orders. Best day Wed 2 Dec.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Daily 30 Bars',
        builder: (context) => Stage(
          child: SfBarChart(
            bars: _bars(30, label: (i) => i % 5 == 0 ? '${i + 4}' : null),
            summary:
                'Revenue RM 6,210.00 from 700 orders. Best day Fri 20 Nov.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Sales',
        builder: (context) => Stage(
          child: SfBarChart(
            bars: [
              for (var i = 0; i < 7; i++)
                SfBar(
                  value: 0,
                  label: '${i + 1}',
                  tooltip: 'Day ${i + 1}\nRM 0.00 · 0 orders',
                ),
            ],
            summary: 'Revenue RM 0.00 from 0 orders.',
          ),
        ),
      ),
    ],
  );
}
