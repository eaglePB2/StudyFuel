import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfStatTileComponent() {
  return WidgetbookComponent(
    name: 'Sf Stat Tile',
    useCases: [
      WidgetbookUseCase(
        name: 'With Delta',
        builder: (context) => const Stage(
          child: SfStatTile(
            label: 'Revenue',
            value: 'RM 1,845.00',
            delta: SfDelta(
              text: '+12% vs previous 7 days',
              tone: SfDeltaTone.up,
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Delta',
        builder: (context) => const Stage(
          child: SfStatTile(label: 'Orders', value: '214'),
        ),
      ),
      WidgetbookUseCase(
        name: 'Two By Two',
        builder: (context) => const Stage(
          child: Row(
            children: [
              Expanded(
                child: SfStatTile(
                  label: 'Revenue',
                  value: 'RM 123,456.78',
                  delta: SfDelta(text: 'New', tone: SfDeltaTone.fresh),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: SfStatTile(label: 'Average order', value: '—'),
              ),
            ],
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => Stage(
          child: SfStatTile(
            label: context.knobs.string(label: 'Label', initialValue: 'Orders'),
            value: context.knobs.string(label: 'Value', initialValue: '214'),
            delta: const SfDelta(
              text: '-8% vs yesterday',
              tone: SfDeltaTone.down,
            ),
          ),
        ),
      ),
    ],
  );
}
