import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Settings-style row: leading icon, label that wraps, optional [value] and
/// a chevron. At least 48dp tall; the whole row is the tap target. A
/// [destructive] row uses the error colour (log out).
class SfListRow extends StatelessWidget {
  const SfListRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Current setting, shown before the chevron.
  final String? value;
  final bool destructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = destructive ? scheme.error : scheme.onSurface;
    final muted = context.sf.textSecondary;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: value == null ? label : '$label, $value',
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SfSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SfSpacing.lg,
              vertical: SfSpacing.sm,
            ),
            // The value is a fixed-flex child capped at half the row, so the
            // label is the only Expanded child and takes every leftover pixel:
            // the chevron always sits flush at the trailing edge.
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  Icon(icon, size: SfSizes.iconMd, color: destructive ? color : muted),
                  const SizedBox(width: SfSpacing.lg),
                  Expanded(
                    child: Text(label, style: text.bodyLarge?.copyWith(color: color)),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: SfSpacing.sm),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        style: text.bodyMedium?.copyWith(color: muted),
                      ),
                    ),
                  ],
                  if (!destructive)
                    Icon(Icons.chevron_right, size: SfSizes.iconMd, color: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
