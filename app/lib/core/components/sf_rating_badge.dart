import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Read-only rating: star icon plus text, e.g. `4.5 (12)`. For rating
/// input use `SfRatingInput`.
class SfRatingBadge extends StatelessWidget {
  const SfRatingBadge({required this.average, required this.count, super.key});

  /// Average out of 5.
  final double average;

  /// Number of ratings.
  final int count;

  /// `4.5 (12)`.
  static String format(double average, int count) =>
      '${average.toStringAsFixed(1)} ($count)';

  /// `rating 4.5 of 5`, also used in the merged label of a card.
  static String spoken(double average) =>
      'rating ${average.toStringAsFixed(1)} of 5';

  @override
  Widget build(BuildContext context) {
    final color = context.sf.textSecondary;
    final noun = count == 1 ? 'rating' : 'ratings';
    return Semantics(
      label: '${spoken(average)}, $count $noun',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: SfSizes.iconSm, color: color),
          const SizedBox(width: SfSpacing.xs),
          Flexible(
            child: Text(
              format(average, count),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
