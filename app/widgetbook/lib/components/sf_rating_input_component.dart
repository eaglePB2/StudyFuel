import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _Interactive extends StatefulWidget {
  const _Interactive();

  @override
  State<_Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<_Interactive> {
  int _value = 0;

  @override
  Widget build(BuildContext context) {
    return SfRatingInput(
      value: _value,
      onChanged: (v) => setState(() => _value = v),
    );
  }
}

WidgetbookComponent sfRatingInputComponent() {
  return WidgetbookComponent(
    name: 'Sf Rating Input',
    useCases: [
      WidgetbookUseCase(
        name: 'Interactive',
        builder: (context) => const Stage(child: _Interactive()),
      ),
      WidgetbookUseCase(
        name: 'Unrated',
        builder: (context) =>
            Stage(child: SfRatingInput(value: 0, onChanged: (_) {})),
      ),
      WidgetbookUseCase(
        name: 'Three Stars',
        builder: (context) =>
            Stage(child: SfRatingInput(value: 3, onChanged: (_) {})),
      ),
      WidgetbookUseCase(
        name: 'Read Only',
        builder: (context) => const Stage(child: SfRatingInput(value: 4)),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfRatingInput(
            value: context.knobs.int.slider(
              label: 'Stars',
              initialValue: 4,
              max: 5,
            ),
            starSize: context.knobs.double.slider(
              label: 'Star size',
              initialValue: 32,
              min: 20,
              max: 64,
            ),
          ),
        ),
      ),
    ],
  );
}
