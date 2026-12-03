import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _Demo extends StatefulWidget {
  const _Demo({required this.labels});

  final List<String> labels;

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => SfRangeControl(
    labels: widget.labels,
    selected: _selected,
    onChanged: (i) => setState(() => _selected = i),
  );
}

WidgetbookComponent sfRangeControlComponent() {
  return WidgetbookComponent(
    name: 'Sf Range Control',
    useCases: [
      WidgetbookUseCase(
        name: 'Today 7 Days 30 Days',
        builder: (context) =>
            const Stage(child: _Demo(labels: ['Today', '7 days', '30 days'])),
      ),
      WidgetbookUseCase(
        name: 'Two Options',
        builder: (context) =>
            const Stage(child: _Demo(labels: ['Active', 'History'])),
      ),
    ],
  );
}
