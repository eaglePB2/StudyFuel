import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Filter chip ([SfChip.new], selectable; shows a check when selected so
/// colour is not the only signal) or a plain label chip ([SfChip.plain]).
class SfChip extends StatelessWidget {
  const SfChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    super.key,
  }) : _selectable = true;

  const SfChip.plain({required this.label, this.icon, super.key})
    : selected = false,
      onSelected = null,
      _selectable = false;

  final String label;
  final bool selected;

  /// Null disables a selectable chip.
  final ValueChanged<bool>? onSelected;
  final IconData? icon;
  final bool _selectable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final avatar = icon == null ? null : Icon(icon, size: SfSizes.iconSm);
    if (!_selectable) {
      return Chip(
        label: Text(label),
        avatar: avatar,
        backgroundColor: scheme.surfaceContainerHighest,
        visualDensity: VisualDensity.compact,
      );
    }
    return FilterChip(
      label: Text(label),
      avatar: avatar,
      selected: selected,
      onSelected: onSelected,
      showCheckmark: true,
      selectedColor: scheme.secondaryContainer,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
