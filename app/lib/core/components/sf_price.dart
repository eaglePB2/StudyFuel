import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Malaysian ringgit price from integer sen (minor units), e.g. `1250` ->
/// `RM 12.50`. Integer minor units avoid float rounding errors. The server is
/// the source of truth for amounts; this only displays them.
class SfPrice extends StatelessWidget {
  const SfPrice({required this.sen, this.originalSen, this.style, super.key});

  /// Current price in sen.
  final int sen;

  /// Optional pre-discount price in sen, shown struck through.
  final int? originalSen;

  /// Overrides the base text style (default: titleMedium).
  final TextStyle? style;

  /// Formats [sen] as `RM 12.50` (negative: `-RM 1.05`). [grouped] adds
  /// thousand separators: `RM 1,845.00` (sales totals).
  static String format(int sen, {bool grouped = false}) {
    final abs = sen.abs();
    final ringgit = grouped
        ? (abs ~/ 100).toString().replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+$)'),
            (_) => ',',
          )
        : '${abs ~/ 100}';
    final cents = (abs % 100).toString().padLeft(2, '0');
    return '${sen < 0 ? '-' : ''}RM $ringgit.$cents';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = style ?? theme.textTheme.titleMedium;
    final current = SfText.tabular(
      base?.copyWith(
        color: base.color ?? theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
    final original = originalSen;
    final label = original == null
        ? format(sen)
        : '${format(sen)}, was ${format(original)}';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SfSpacing.sm,
        children: [
          Text(format(sen), style: current),
          if (original != null)
            Text(
              format(original),
              style: SfText.tabular(base).copyWith(
                color: context.sf.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
        ],
      ),
    );
  }
}
