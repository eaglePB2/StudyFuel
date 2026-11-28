import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfStatusBadgeComponent() {
  return WidgetbookComponent(
    name: 'Sf Status Badge',
    useCases: [
      for (final s in OrderStatus.values)
        WidgetbookUseCase(
          name: s.label,
          builder: (context) => Stage(child: SfStatusBadge(status: s)),
        ),
      WidgetbookUseCase(
        name: 'All Statuses',
        builder: (context) => Stage(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in OrderStatus.values) SfStatusBadge(status: s),
            ],
          ),
        ),
      ),
    ],
  );
}
