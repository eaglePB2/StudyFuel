import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

class _TypographyPage extends StatelessWidget {
  const _TypographyPage();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final roles = <String, TextStyle?>{
      'displayLarge': t.displayLarge,
      'displayMedium': t.displayMedium,
      'displaySmall': t.displaySmall,
      'headlineLarge': t.headlineLarge,
      'headlineMedium': t.headlineMedium,
      'headlineSmall': t.headlineSmall,
      'titleLarge': t.titleLarge,
      'titleMedium': t.titleMedium,
      'titleSmall': t.titleSmall,
      'bodyLarge': t.bodyLarge,
      'bodyMedium': t.bodyMedium,
      'bodySmall': t.bodySmall,
      'labelLarge': t.labelLarge,
      'labelMedium': t.labelMedium,
      'labelSmall': t.labelSmall,
    };
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Typography (${SfText.fontFamily})', style: t.headlineSmall),
          const StageLabel('Material 3 type scale'),
          for (final e in roles.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: SfSpacing.sm),
              child: Text(
                '${e.key} - Sample Chicken Rice',
                style: e.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const StageLabel('Tabular figures (prices, times, order codes)'),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Proportional', style: t.labelMedium),
                    Text('1111', style: t.titleLarge),
                    Text('8888', style: t.titleLarge),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tabular', style: t.labelMedium),
                    Text('1111', style: SfText.tabular(t.titleLarge)),
                    Text('8888', style: SfText.tabular(t.titleLarge)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

WidgetbookComponent typographyFoundation() {
  return WidgetbookComponent(
    name: 'Typography',
    useCases: [
      WidgetbookUseCase(
        name: 'Type Scale',
        builder: (context) => const _TypographyPage(),
      ),
    ],
  );
}
