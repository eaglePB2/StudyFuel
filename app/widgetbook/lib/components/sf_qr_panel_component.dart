import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/demo_data.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfQrPanelComponent() {
  final code = DemoData.orders.first.code;
  return WidgetbookComponent(
    name: 'Sf Qr Panel',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => Stage(child: SfQrPanel(data: code)),
      ),
      WidgetbookUseCase(
        name: 'Small',
        builder: (context) => Stage(child: SfQrPanel(data: code, maxSize: 160)),
      ),
      WidgetbookUseCase(
        name: 'Long Payload',
        builder: (context) => Stage(
          child: SfQrPanel(
            data: '$code|${DemoData.longMerchantName}|${'x' * 120}',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfQrPanel(
            data: context.knobs.string(label: 'Data', initialValue: code),
            maxSize: context.knobs.double.slider(
              label: 'Max size',
              initialValue: 240,
              min: 120,
              max: 320,
            ),
          ),
        ),
      ),
    ],
  );
}
