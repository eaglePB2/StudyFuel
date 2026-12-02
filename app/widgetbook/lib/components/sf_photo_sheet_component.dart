import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfPhotoSheetComponent() {
  Widget sheet({required bool hasPhoto}) => Stage(
    child: SfPhotoSheet(
      hasPhoto: hasPhoto,
      onPick: (_) async => 'Photo updated',
      onRemove: () async => 'Photo removed',
      apiMessage: (e) => e.message,
    ),
  );
  return WidgetbookComponent(
    name: 'Sf Photo Sheet',
    useCases: [
      WidgetbookUseCase(
        name: 'No Photo',
        builder: (context) => sheet(hasPhoto: false),
      ),
      WidgetbookUseCase(
        name: 'With Photo',
        builder: (context) => sheet(hasPhoto: true),
      ),
    ],
  );
}
