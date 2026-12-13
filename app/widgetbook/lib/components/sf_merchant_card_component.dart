import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/demo_photo.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfMerchantCardComponent() {
  final open = DemoData.merchants[0];
  final closed = DemoData.merchants[2];
  return WidgetbookComponent(
    name: 'Sf Merchant Card',
    useCases: [
      WidgetbookUseCase(
        name: 'Open',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: open.name,
            isOpen: open.isOpen,
            tags: open.tags,
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'With Photo',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: open.name,
            isOpen: open.isOpen,
            tags: open.tags,
            imageProvider: demoPhoto,
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Closed',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: DemoData.merchants[1].name,
            isOpen: false,
            tags: DemoData.merchants[1].tags,
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Paused',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: open.name,
            isOpen: false,
            isPaused: true,
            pausedBackAt: '14:30',
            tags: open.tags,
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Long Name Overflow',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: closed.name,
            isOpen: closed.isOpen,
            tags: closed.tags,
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Tags',
        builder: (context) =>
            Stage(child: SfMerchantCard(name: open.name, isOpen: true)),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfMerchantCard(
            name: context.knobs.string(label: 'Name', initialValue: open.name),
            isOpen: context.knobs.boolean(label: 'Open', initialValue: true),
            tags: open.tags,
            onTap: () {},
          ),
        ),
      ),
    ],
  );
}
