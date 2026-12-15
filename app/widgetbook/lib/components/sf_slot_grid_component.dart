import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

List<SfSlotOption> _times(int n, {Set<int> full = const {}}) => [
  for (var i = 0; i < n; i++)
    SfSlotOption(
      label: '${12 + i ~/ 4}:${(i % 4 * 15).toString().padLeft(2, '0')}',
      available: !full.contains(i),
    ),
];

class _Demo extends StatefulWidget {
  const _Demo({required this.options, this.initial});

  final List<SfSlotOption> options;
  final int? initial;

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  late int? _selected = widget.initial;

  @override
  Widget build(BuildContext context) => SfSlotGrid(
    options: widget.options,
    selected: _selected,
    onSelected: (i) => setState(() => _selected = i),
  );
}

WidgetbookComponent sfSlotGridComponent() {
  return WidgetbookComponent(
    name: 'Sf Slot Grid',
    useCases: [
      WidgetbookUseCase(
        name: 'None Selected',
        builder: (context) => Stage(child: _Demo(options: _times(6))),
      ),
      WidgetbookUseCase(
        name: 'One Selected',
        builder: (context) =>
            Stage(child: _Demo(options: _times(6), initial: 1)),
      ),
      WidgetbookUseCase(
        name: 'Some Full',
        builder: (context) => Stage(
          child: _Demo(options: _times(6, full: {1, 4}), initial: 2),
        ),
      ),
      WidgetbookUseCase(
        name: 'All Full',
        builder: (context) => Stage(
          child: _Demo(options: _times(6, full: {0, 1, 2, 3, 4, 5})),
        ),
      ),
      WidgetbookUseCase(
        name: '12 Chips',
        builder: (context) =>
            Stage(scroll: true, child: _Demo(options: _times(12), initial: 5)),
      ),
      WidgetbookUseCase(
        name: 'Large Text Scale',
        builder: (context) => Stage(
          scroll: true,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: _Demo(options: _times(9, full: {2, 5})),
          ),
        ),
      ),
    ],
  );
}
