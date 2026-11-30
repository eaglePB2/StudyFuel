import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfInfoRowComponent() {
  return WidgetbookComponent(
    name: 'Sf Info Row',
    useCases: [
      WidgetbookUseCase(
        name: 'Phone',
        builder: (context) => const Stage(
          child: SfInfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: '+60 3 1234 5678',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Contact Block',
        builder: (context) => const Stage(
          child: Column(
            children: [
              SfInfoRow(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: '+60 3 1234 5678',
              ),
              SfInfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: 'stall@example.test',
              ),
              SfInfoRow(
                icon: Icons.place_outlined,
                label: 'Address',
                value: 'Block B, ground floor',
              ),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Long Address',
        builder: (context) => const Stage(
          child: SfInfoRow(
            icon: Icons.place_outlined,
            label: 'Address',
            value:
                'Block B, ground floor, Faculty of Computing, '
                'Sample University Campus, 12345 Example City',
          ),
        ),
      ),
    ],
  );
}
