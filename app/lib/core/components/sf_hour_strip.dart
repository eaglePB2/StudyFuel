import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// A compact strip of slim bars, one per hour of the day, under a [label]
/// such as "Busiest 12:00–13:00". The [highlight] bar is drawn in the primary
/// colour, the rest in a neutral that still has 3:1 contrast.
class SfHourStrip extends StatelessWidget {
  const SfHourStrip({
    required this.counts,
    required this.label,
    this.highlight,
    this.height = 40,
    super.key,
  });

  /// One count per hour, 00 to 23.
  final List<int> counts;
  final String label;

  /// Index of the bar to emphasise (e.g. the busiest hour).
  final int? highlight;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final top = counts.fold<int>(0, (m, c) => c > m ? c : m);
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: SfSpacing.sm),
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var h = 0; h < counts.length; h++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: FractionallySizedBox(
                        heightFactor: top == 0
                            ? 0.04
                            : (counts[h] / top).clamp(0.04, 1.0),
                        child: ColoredBox(
                          color: h == highlight
                              ? scheme.primary
                              : scheme.outline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
