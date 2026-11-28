import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:widgetbook/widgetbook.dart';

SfFormScaffold _login({Widget? banner, bool loading = false, int extra = 0}) =>
    SfFormScaffold(
      title: 'Welcome back',
      banner: banner,
      actions: [
        SfButton(
          label: 'Log in',
          fullWidth: true,
          isLoading: loading,
          onPressed: () {},
        ),
        SfButton(
          label: 'Create account',
          variant: SfButtonVariant.outlined,
          fullWidth: true,
          onPressed: () {},
        ),
      ],
      children: [
        const SfTextField(label: 'Email', labelPosition: SfLabelPosition.above),
        const SfTextField(
          label: 'Password',
          labelPosition: SfLabelPosition.above,
          obscureToggle: true,
        ),
        for (var i = 0; i < extra; i++)
          SfTextField(
            label: 'Extra field ${i + 1}',
            labelPosition: SfLabelPosition.above,
          ),
      ],
    );

WidgetbookComponent sfFormScaffoldComponent() {
  return WidgetbookComponent(
    name: 'Sf Form Scaffold',
    useCases: [
      WidgetbookUseCase(name: 'Default', builder: (context) => _login()),
      WidgetbookUseCase(
        name: 'Error Banner',
        builder: (context) => _login(
          banner: const SfInlineBanner(
            message: 'Wrong email or password. Please try again.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Loading',
        builder: (context) => _login(loading: true),
      ),
      WidgetbookUseCase(
        name: 'Long Form Scrolls',
        builder: (context) => _login(extra: 8),
      ),
    ],
  );
}
