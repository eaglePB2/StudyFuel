import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfHiddenByAdminBadgeComponent() {
  return WidgetbookComponent(
    name: 'Sf Hidden By Admin Badge',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => const Stage(child: SfHiddenByAdminBadge()),
      ),
    ],
  );
}
