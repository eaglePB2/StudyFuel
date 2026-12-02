import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

const _items = [
  (quantity: 2, name: 'Sample Chicken Rice'),
  (quantity: 1, name: 'Sample Iced Tea'),
];

WidgetbookComponent sfResultSheetComponent() {
  return WidgetbookComponent(
    name: 'Sf Result Sheet',
    useCases: [
      WidgetbookUseCase(
        name: 'Success',
        builder: (context) => Stage(
          child: SfResultSheet(
            tone: SfResultTone.success,
            title: 'Handed over',
            code: 'DEMO-1042',
            customer: 'Aina R.',
            items: _items,
            primaryLabel: 'Scan next',
            onPrimary: () {},
            secondaryLabel: 'Done',
            onSecondary: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Warning',
        builder: (context) => Stage(
          child: SfResultSheet(
            tone: SfResultTone.warning,
            title: 'Already handed over today at 09:40',
            code: 'DEMO-1042',
            customer: 'Aina R.',
            items: _items,
            primaryLabel: 'Scan next',
            onPrimary: () {},
            secondaryLabel: 'Done',
            onSecondary: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Not Found',
        builder: (context) => Stage(
          child: SfResultSheet(
            tone: SfResultTone.error,
            title: 'No order with that code at your stall',
            primaryLabel: 'Try again',
            onPrimary: () {},
            secondaryLabel: 'Done',
            onSecondary: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Error With Retry',
        builder: (context) => Stage(
          child: SfResultSheet(
            tone: SfResultTone.error,
            title: "Couldn't hand over",
            message:
                'Could not reach the server. Check your connection and try '
                'again.',
            primaryLabel: 'Retry',
            onPrimary: () {},
            secondaryLabel: 'Done',
            onSecondary: () {},
          ),
        ),
      ),
    ],
  );
}
