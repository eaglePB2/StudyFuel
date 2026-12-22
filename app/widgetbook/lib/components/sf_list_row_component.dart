import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfListRowComponent() {
  return WidgetbookComponent(
    name: 'Sf List Row',
    useCases: [
      WidgetbookUseCase(
        name: 'Settings Group',
        builder: (context) => Stage(
          child: Column(
            children: [
              SfListRow(
                icon: Icons.person_outline,
                label: 'Edit profile',
                onTap: () {},
              ),
              SfListRow(
                icon: Icons.brightness_6_outlined,
                label: 'Appearance',
                value: 'System default',
                onTap: () {},
              ),
              SfListRow(
                icon: Icons.dark_mode_outlined,
                label: 'Theme',
                value: 'Dark',
                onTap: () {},
              ),
              SfListRow(
                icon: Icons.logout,
                label: 'Log out',
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Long Label',
        builder: (context) => Stage(
          child: SfListRow(
            icon: Icons.help_outline,
            label: 'A much longer label that has to wrap onto lines',
            value: 'A long value',
            onTap: () {},
          ),
        ),
      ),
    ],
  );
}
