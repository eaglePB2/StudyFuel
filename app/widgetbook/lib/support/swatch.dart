import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel_widgetbook/support/contrast.dart';

/// A colour pair: [bg] with [fg] text on top and the measured contrast ratio.
class Swatch extends StatelessWidget {
  const Swatch({
    required this.name,
    required this.bg,
    required this.fg,
    super.key,
  });

  final String name;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$name ${contrastLabel(fg, bg)}',
      child: Container(
        width: 156,
        padding: const EdgeInsets.all(SfSpacing.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: SfRadius.mdAll,
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: text.labelLarge?.copyWith(color: fg)),
            const SizedBox(height: SfSpacing.xs),
            Text(
              contrastLabel(fg, bg),
              style: text.bodySmall?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
