import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_rating_input.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// An average rating for a period: stars, `4.4 · 12 ratings`, an optional
/// comparison line ([delta]) and an optional [footer] (all-time figure).
/// A null [average] shows [emptyText] instead.
class SfRatingSummary extends StatelessWidget {
  const SfRatingSummary({
    required this.average,
    required this.count,
    required this.emptyText,
    this.delta,
    this.footer,
    super.key,
  });

  final double? average;
  final int count;
  final String emptyText;
  final Widget? delta;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: context.sf.textSecondary);
    final avg = average;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (avg == null)
                Text(emptyText, style: text.bodyLarge)
              else ...[
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SfSpacing.sm,
                  children: [
                    ExcludeSemantics(
                      child: SfRatingInput(value: avg.round(), starSize: 24),
                    ),
                    Text(
                      '${avg.toStringAsFixed(1)} · '
                      '$count ${count == 1 ? 'rating' : 'ratings'}',
                      style: SfText.tabular(
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                if (delta != null) ...[
                  const SizedBox(height: SfSpacing.sm),
                  delta!,
                ],
              ],
              if (footer != null) ...[
                const SizedBox(height: SfSpacing.sm),
                Text(footer!, style: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
