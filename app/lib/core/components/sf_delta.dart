import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_delta_tone.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// A change against the previous period: arrow icon plus text such as
/// `+12% vs yesterday`. The arrow and the sign carry the direction; colour
/// does not (red is reserved for errors), so it stays in the secondary text
/// colour.
class SfDelta extends StatelessWidget {
  const SfDelta({required this.text, required this.tone, super.key});

  final String text;
  final SfDeltaTone tone;

  static IconData iconFor(SfDeltaTone tone) => switch (tone) {
    SfDeltaTone.up => Icons.arrow_upward,
    SfDeltaTone.down => Icons.arrow_downward,
    SfDeltaTone.flat => Icons.remove,
    SfDeltaTone.fresh => Icons.fiber_new_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final color = context.sf.textSecondary;
    final spoken = switch (tone) {
      SfDeltaTone.up => 'Up, $text',
      SfDeltaTone.down => 'Down, $text',
      _ => text,
    };
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(iconFor(tone), size: SfSizes.iconSm, color: color),
          ),
          const SizedBox(width: SfSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
