import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Pick one of a few ranges, e.g. Today / 7 days / 30 days: a 48dp segmented
/// control. [selected] is an index into [labels].
class SfRangeControl extends StatelessWidget {
  const SfRangeControl({
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.semanticLabel = 'Range',
    this.disabled = const {},
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final String semanticLabel;

  /// Indexes of [labels] that cannot be chosen.
  final Set<int> disabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: SegmentedButton<int>(
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, SfSizes.minTouchTarget)),
        ),
        showSelectedIcon: false,
        segments: [
          for (var i = 0; i < labels.length; i++)
            ButtonSegment(
              value: i,
              label: Text(labels[i]),
              enabled: !disabled.contains(i),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
