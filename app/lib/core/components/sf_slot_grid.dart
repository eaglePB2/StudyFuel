import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_slot_option.dart';
import 'package:studyfuel/core/components/sf_slot_tile.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Pickup times as a wrapping grid (3 per row on a phone), one selectable.
/// Full times stay in the grid, disabled. [selected] indexes [options]; null
/// means none chosen.
class SfSlotGrid extends StatelessWidget {
  const SfSlotGrid({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<SfSlotOption> options;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth < 480 ? 3 : 5;
        final width = (box.maxWidth - SfSpacing.sm * (columns - 1)) / columns;
        return Semantics(
          container: true,
          label: 'Pickup times',
          child: Wrap(
            spacing: SfSpacing.sm,
            runSpacing: SfSpacing.sm,
            children: [
              for (var i = 0; i < options.length; i++)
                SizedBox(
                  width: width,
                  child: SfSlotTile(
                    option: options[i],
                    selected: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
