import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfStatusPillComponent() {
  return WidgetbookComponent(
    name: 'Sf Status Pill',
    useCases: [
      WidgetbookUseCase(
        name: 'Open',
        builder: (context) => const Stage(child: SfStatusPill.open()),
      ),
      WidgetbookUseCase(
        name: 'Closed',
        builder: (context) => const Stage(child: SfStatusPill.closed()),
      ),
      WidgetbookUseCase(
        name: 'Sold Out',
        builder: (context) => const Stage(child: SfStatusPill.soldOut()),
      ),
      WidgetbookUseCase(
        name: 'Paused',
        builder: (context) => Stage(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SfStatusPill.paused(),
              SfStatusPill.paused(backAt: '14:30'),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'All States',
        builder: (context) => Stage(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const SfStatusPill.open(),
              const SfStatusPill.closed(),
              const SfStatusPill.soldOut(),
              SfStatusPill.paused(backAt: '14:30'),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfStatusPill(
            label: context.knobs.string(label: 'Label', initialValue: 'Open'),
            icon: Icons.check_circle,
            tone: context.knobs.object.dropdown(
              label: 'Tone',
              options: SfStatusPillTone.values,
              labelBuilder: (t) => t.name,
            ),
          ),
        ),
      ),
    ],
  );
}
