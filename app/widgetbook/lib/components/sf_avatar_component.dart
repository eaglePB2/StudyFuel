import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfAvatarComponent() {
  return WidgetbookComponent(
    name: 'Sf Avatar',
    useCases: [
      WidgetbookUseCase(
        name: 'Initials',
        builder: (context) => const Stage(
          child: SfAvatar(name: 'Aina Rahman', semanticLabel: 'Profile photo'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Editable',
        builder: (context) => Stage(
          child: SfAvatar(
            name: 'Aina Rahman',
            semanticLabel: 'Profile photo. Double tap to change it.',
            onTap: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Broken Image Falls Back',
        builder: (context) => const Stage(
          child: SfAvatar(
            name: 'Lee',
            imageUrl: 'http://127.0.0.1:1/missing.jpg',
            semanticLabel: 'Profile photo',
          ),
        ),
      ),
    ],
  );
}
