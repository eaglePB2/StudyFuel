import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_hidden_by_admin_badge.dart';
import 'package:studyfuel/core/components/sf_rating_input.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// One review on a stall screen: stars, the food it is about, the comment
/// (or "No comment") and a byline such as `Aina R. · 2 days ago`. One
/// screen-reader node.
class SfReviewTile extends StatelessWidget {
  const SfReviewTile({
    required this.stars,
    required this.foodName,
    required this.byline,
    this.comment,
    this.hiddenReason,
    super.key,
  });

  final int stars;
  final String foodName;
  final String byline;

  /// Null shows "No comment".
  final String? comment;

  /// Non-null when an admin hid the review: shows the badge and this reason
  /// (may be empty) and dims the text.
  final String? hiddenReason;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.sf.textSecondary;
    final comment = this.comment;
    final hiddenReason = this.hiddenReason;
    final hidden = hiddenReason != null;
    final dim = hidden ? muted : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: '$stars ${stars == 1 ? 'star' : 'stars'}',
                excludeSemantics: true,
                child: SfRatingInput(value: stars, starSize: 20),
              ),
              const SizedBox(height: SfSpacing.xs),
              if (hidden) ...[
                const SfHiddenByAdminBadge(),
                if (hiddenReason.isNotEmpty)
                  Text(hiddenReason, style: text.bodyMedium),
                const SizedBox(height: SfSpacing.xs),
              ],
              Text(foodName, style: text.titleSmall?.copyWith(color: dim)),
              const SizedBox(height: SfSpacing.xs),
              Text(
                comment ?? 'No comment',
                style: comment == null
                    ? text.bodyLarge?.copyWith(
                        color: muted,
                        fontStyle: FontStyle.italic,
                      )
                    : text.bodyLarge?.copyWith(color: dim),
              ),
              const SizedBox(height: SfSpacing.xs),
              Text(byline, style: text.bodyMedium?.copyWith(color: muted)),
            ],
          ),
        ),
      ),
    );
  }
}
