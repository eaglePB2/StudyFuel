import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _SpacingRadiusPage extends StatelessWidget {
  const _SpacingRadiusPage();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    const spacing = <String, double>{
      'xs': SfSpacing.xs,
      'sm': SfSpacing.sm,
      'md': SfSpacing.md,
      'lg': SfSpacing.lg,
      'xl': SfSpacing.xl,
      'xxl': SfSpacing.xxl,
      'xxxl': SfSpacing.xxxl,
    };
    const radii = <String, double>{
      'sm': SfRadius.sm,
      'md': SfRadius.md,
      'lg': SfRadius.lg,
      'full': SfRadius.full,
    };
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spacing and radius', style: t.headlineSmall),
          const StageLabel('Spacing'),
          for (final e in spacing.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: SfSpacing.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${e.key} ${e.value.toInt()}',
                      style: t.bodyMedium,
                    ),
                  ),
                  Container(width: e.value, height: 16, color: scheme.primary),
                ],
              ),
            ),
          const StageLabel('Radius'),
          Wrap(
            spacing: SfSpacing.lg,
            runSpacing: SfSpacing.lg,
            children: [
              for (final e in radii.entries)
                Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        border: Border.all(color: scheme.primary, width: 2),
                        borderRadius: BorderRadius.circular(
                          e.value > 36 ? 36 : e.value,
                        ),
                      ),
                    ),
                    const SizedBox(height: SfSpacing.xs),
                    Text('${e.key} ${e.value.toInt()}', style: t.bodySmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

WidgetbookComponent spacingRadiusFoundation() {
  return WidgetbookComponent(
    name: 'Spacing and Radius',
    useCases: [
      WidgetbookUseCase(
        name: 'Tokens',
        builder: (context) => const _SpacingRadiusPage(),
      ),
    ],
  );
}
