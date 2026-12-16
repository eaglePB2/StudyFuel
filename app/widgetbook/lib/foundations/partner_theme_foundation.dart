import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:studyfuel_widgetbook/support/swatch.dart';
import 'package:widgetbook/widgetbook.dart';

/// One brand's accent, controls and statuses, rendered under [theme].
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final s = Theme.of(context).colorScheme;
          return Container(
            width: 360,
            padding: const EdgeInsets.all(SfSpacing.lg),
            color: s.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: s.onSurface),
                ),
                const SizedBox(height: SfSpacing.md),
                Wrap(
                  spacing: SfSpacing.sm,
                  runSpacing: SfSpacing.sm,
                  children: [
                    Swatch(name: 'primary', bg: s.primary, fg: s.onPrimary),
                    Swatch(
                      name: 'primaryContainer',
                      bg: s.primaryContainer,
                      fg: s.onPrimaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: SfSpacing.md),
                FilledButton(onPressed: () {}, child: const Text('Filled')),
                const SizedBox(height: SfSpacing.sm),
                OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                const SizedBox(height: SfSpacing.md),
                Wrap(
                  spacing: SfSpacing.sm,
                  runSpacing: SfSpacing.sm,
                  children: [
                    for (final st in OrderStatus.values)
                      SfStatusBadge(status: st),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PartnerThemePage extends StatelessWidget {
  const _PartnerThemePage();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Student vs PartnerFuel', style: t.headlineSmall),
          const SizedBox(height: SfSpacing.xs),
          Text(
            'Only the primary family changes. The five status colours and error are identical.',
            style: t.bodyLarge,
          ),
          const StageLabel('Light'),
          Wrap(
            spacing: SfSpacing.lg,
            runSpacing: SfSpacing.lg,
            children: [
              _BrandPanel(title: 'StudyFuel', theme: SfTheme.light()),
              _BrandPanel(title: 'PartnerFuel', theme: SfTheme.partnerLight()),
            ],
          ),
          const StageLabel('Dark'),
          Wrap(
            spacing: SfSpacing.lg,
            runSpacing: SfSpacing.lg,
            children: [
              _BrandPanel(title: 'StudyFuel', theme: SfTheme.dark()),
              _BrandPanel(title: 'PartnerFuel', theme: SfTheme.partnerDark()),
            ],
          ),
        ],
      ),
    );
  }
}

WidgetbookComponent partnerThemeFoundation() {
  return WidgetbookComponent(
    name: 'Partner Theme',
    useCases: [
      WidgetbookUseCase(
        name: 'Student vs Partner',
        builder: (context) => const _PartnerThemePage(),
      ),
    ],
  );
}
