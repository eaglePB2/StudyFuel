import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookUseCase _case(String name, SfTextField Function() field) =>
    WidgetbookUseCase(
      name: name,
      builder: (context) => Stage(child: field()),
    );

WidgetbookComponent sfTextFieldComponent() {
  return WidgetbookComponent(
    name: 'Sf Text Field',
    useCases: [
      _case(
        'Label Inside',
        () => const SfTextField(label: 'Email', hintText: 'name@example.edu'),
      ),
      _case(
        'Label Above',
        () => const SfTextField(
          label: 'Email',
          labelPosition: SfLabelPosition.above,
          hintText: 'name@example.edu',
        ),
      ),
      _case(
        'Helper Text',
        () => const SfTextField(
          label: 'Student email',
          helperText: 'Use your university address',
          prefixIcon: Icons.mail_outline,
        ),
      ),
      _case(
        'Error',
        () => const SfTextField(
          label: 'Email',
          errorText: 'Enter a valid university email',
          prefixIcon: Icons.mail_outline,
        ),
      ),
      _case(
        'Password',
        () => const SfTextField(
          label: 'Password',
          obscureToggle: true,
          prefixIcon: Icons.lock_outline,
        ),
      ),
      _case(
        'Disabled',
        () => const SfTextField(label: 'Email', enabled: false),
      ),
      _case(
        'Multiline',
        () => const SfTextField(
          label: 'Note for the stall',
          labelPosition: SfLabelPosition.above,
          maxLines: 4,
        ),
      ),
    ],
  );
}
