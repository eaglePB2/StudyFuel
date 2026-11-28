import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:studyfuel_widgetbook/support/swatch.dart';
import 'package:widgetbook/widgetbook.dart';

class _ColorsPage extends StatelessWidget {
  const _ColorsPage();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final sf = context.sf;
    final roles = <Swatch>[
      Swatch(name: 'primary', bg: s.primary, fg: s.onPrimary),
      Swatch(
        name: 'primaryContainer',
        bg: s.primaryContainer,
        fg: s.onPrimaryContainer,
      ),
      Swatch(name: 'secondary', bg: s.secondary, fg: s.onSecondary),
      Swatch(
        name: 'secondaryContainer',
        bg: s.secondaryContainer,
        fg: s.onSecondaryContainer,
      ),
      Swatch(name: 'tertiary', bg: s.tertiary, fg: s.onTertiary),
      Swatch(
        name: 'tertiaryContainer',
        bg: s.tertiaryContainer,
        fg: s.onTertiaryContainer,
      ),
      Swatch(name: 'error', bg: s.error, fg: s.onError),
      Swatch(
        name: 'errorContainer',
        bg: s.errorContainer,
        fg: s.onErrorContainer,
      ),
      Swatch(name: 'surface', bg: s.surface, fg: s.onSurface),
      Swatch(
        name: 'surface / variant text',
        bg: s.surface,
        fg: s.onSurfaceVariant,
      ),
      Swatch(name: 'surfaceContainer', bg: s.surfaceContainer, fg: s.onSurface),
      Swatch(name: 'textSecondary', bg: s.surface, fg: sf.textSecondary),
    ];
    final brand = <Swatch>[
      Swatch(name: 'brandBlue', bg: sf.brandBlue, fg: s.onPrimary),
      Swatch(name: 'brandGreen', bg: sf.brandGreen, fg: s.onTertiary),
      Swatch(name: 'brandGrey', bg: sf.brandGrey, fg: sf.collected.fg),
    ];
    final statuses = <Swatch>[
      for (final st in OrderStatus.values)
        Swatch(
          name: 'status ${st.label.toLowerCase()}',
          bg: st.colors(sf).bg,
          fg: st.colors(sf).fg,
        ),
    ];
    return Stage(
      scroll: true,
      center: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Colors', style: Theme.of(context).textTheme.headlineSmall),
          const StageLabel('Color scheme roles (text on background)'),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.sm,
            children: roles,
          ),
          const StageLabel('Brand'),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.sm,
            children: brand,
          ),
          const StageLabel('Order status (on-colour on status colour)'),
          Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.sm,
            children: statuses,
          ),
        ],
      ),
    );
  }
}

WidgetbookComponent colorsFoundation() {
  return WidgetbookComponent(
    name: 'Colors',
    useCases: [
      WidgetbookUseCase(
        name: 'Swatches',
        builder: (context) => const _ColorsPage(),
      ),
    ],
  );
}
