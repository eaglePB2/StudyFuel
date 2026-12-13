import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/demo_photo.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfNetworkImageComponent() {
  return WidgetbookComponent(
    name: 'Sf Network Image',
    useCases: [
      WidgetbookUseCase(
        name: 'Loading',
        builder: (context) => const Stage(
          child: SfNetworkImage(
            provider: PendingImage(),
            fallbackIcon: Icons.restaurant_menu,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Loaded',
        builder: (context) => Stage(
          child: SfNetworkImage(
            provider: demoPhoto,
            fallbackIcon: Icons.restaurant_menu,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Error Falls Back',
        builder: (context) => const Stage(
          child: SfNetworkImage(
            url: 'http://127.0.0.1:1/missing.jpg',
            fallbackIcon: Icons.restaurant_menu,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Url',
        builder: (context) => const Stage(
          child: SfNetworkImage(fallbackIcon: Icons.storefront),
        ),
      ),
    ],
  );
}
