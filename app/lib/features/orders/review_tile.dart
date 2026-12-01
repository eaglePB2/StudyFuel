import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// One review: stars, reviewer and how long ago, then the comment.
class ReviewTile extends StatelessWidget {
  const ReviewTile({required this.review, required this.now, super.key});

  final Review review;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.sf.textSecondary);
    final comment = review.comment;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SfSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SfRatingInput(value: review.stars, starSize: 20),
            const SizedBox(height: SfSpacing.xs),
            Text(
              '${review.reviewer} · ${relativeDate(review.updatedAt, now)}',
              style: muted,
            ),
            if (comment != null) ...[
              const SizedBox(height: SfSpacing.xs),
              Text(comment, style: text.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
