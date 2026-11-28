import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfErrorStateComponent() {
  return WidgetbookComponent(
    name: 'Sf Error State',
    useCases: [
      WidgetbookUseCase(
        name: 'With Retry',
        builder: (context) => Stage(
          child: SfErrorState(
            message: 'We could not load the menu. Check your connection.',
            onRetry: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Retry',
        builder: (context) => const Stage(
          child: SfErrorState(message: 'This stall is no longer available.'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Custom Title',
        builder: (context) => Stage(
          child: SfErrorState(
            title: 'Offline',
            message: 'Reconnect to see your orders.',
            retryLabel: 'Reload',
            onRetry: () {},
          ),
        ),
      ),
    ],
  );
}
