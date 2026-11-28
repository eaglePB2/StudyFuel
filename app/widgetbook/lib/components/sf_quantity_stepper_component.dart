import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _Interactive extends StatefulWidget {
  const _Interactive({this.min = 0, this.max = 99});

  final int min;
  final int max;

  @override
  State<_Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<_Interactive> {
  late int _value = 1;

  @override
  Widget build(BuildContext context) {
    return SfQuantityStepper(
      value: _value,
      min: widget.min,
      max: widget.max,
      itemLabel: 'Sample Chicken Rice',
      onChanged: (v) => setState(() => _value = v),
    );
  }
}

WidgetbookComponent sfQuantityStepperComponent() {
  return WidgetbookComponent(
    name: 'Sf Quantity Stepper',
    useCases: [
      WidgetbookUseCase(
        name: 'Interactive',
        builder: (context) => const Stage(child: _Interactive()),
      ),
      WidgetbookUseCase(
        name: 'At Minimum',
        builder: (context) =>
            Stage(child: SfQuantityStepper(value: 0, onChanged: (_) {})),
      ),
      WidgetbookUseCase(
        name: 'At Maximum',
        builder: (context) => Stage(
          child: SfQuantityStepper(value: 5, max: 5, onChanged: (_) {}),
        ),
      ),
      WidgetbookUseCase(
        name: 'Disabled',
        builder: (context) =>
            const Stage(child: SfQuantityStepper(value: 2, onChanged: null)),
      ),
      WidgetbookUseCase(
        name: 'Min One Interactive',
        builder: (context) => const Stage(child: _Interactive(min: 1, max: 5)),
      ),
    ],
  );
}
