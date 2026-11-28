import 'package:flutter/widgets.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfCodeInputComponent() {
  return WidgetbookComponent(
    name: 'Sf Code Input',
    useCases: [
      WidgetbookUseCase(
        name: 'Empty',
        builder: (context) => const Stage(child: SfCodeInput()),
      ),
      WidgetbookUseCase(
        name: 'Partly Filled',
        builder: (context) => Stage(
          child: SfCodeInput(controller: TextEditingController(text: '48')),
        ),
      ),
      WidgetbookUseCase(
        name: 'Filled',
        builder: (context) => Stage(
          child: SfCodeInput(controller: TextEditingController(text: '483920')),
        ),
      ),
      WidgetbookUseCase(
        name: 'Error',
        builder: (context) => Stage(
          child: SfCodeInput(
            controller: TextEditingController(text: '111111'),
            errorText: 'That code is not right. Check it and try again.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Disabled',
        builder: (context) => Stage(
          child: SfCodeInput(
            controller: TextEditingController(text: '483'),
            enabled: false,
          ),
        ),
      ),
    ],
  );
}
