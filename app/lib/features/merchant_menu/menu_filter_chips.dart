import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';

/// All / On menu / Off menu / Low stock with their totals. Scrolls sideways,
/// so it survives large text.
class MenuFilterChips extends StatelessWidget {
  const MenuFilterChips({
    required this.selected,
    required this.counts,
    required this.onSelected,
    super.key,
  });

  final MenuFilter selected;
  final MenuCounts counts;
  final ValueChanged<MenuFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
      child: Row(
        children: [
          for (final f in MenuFilter.values) ...[
            SfChip(
              key: Key('menu-chip-${f.name}'),
              label: '${f.label} ${counts.of(f)}',
              selected: f == selected,
              onSelected: (_) => onSelected(f),
            ),
            const SizedBox(width: SfSpacing.sm),
          ],
        ],
      ),
    );
  }
}
