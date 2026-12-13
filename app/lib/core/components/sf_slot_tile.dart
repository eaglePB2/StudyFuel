import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_slot_option.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// One time of an `SfSlotGrid`: at least 48dp tall; a full slot is disabled
/// and says "Full" in words, not only by colour.
class SfSlotTile extends StatelessWidget {
  const SfSlotTile({
    required this.option,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final SfSlotOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final full = !option.available;
    final fg = selected
        ? scheme.onTertiary
        : full
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !full,
      label: full ? '${option.label}, full' : option.label,
      excludeSemantics: true,
      onTap: full ? null : onTap,
      child: Material(
        color: selected
            ? scheme.tertiary
            : full
            ? scheme.surfaceContainerHighest
            : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: SfRadius.mdAll,
          side: selected || full
              ? BorderSide.none
              : BorderSide(color: scheme.outline),
        ),
        child: InkWell(
          borderRadius: SfRadius.mdAll,
          onTap: full ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SfSizes.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SfSpacing.sm,
                vertical: SfSpacing.xs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    option.label,
                    style: text.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : null,
                    ),
                  ),
                  if (full)
                    Text('Full', style: text.labelSmall?.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
