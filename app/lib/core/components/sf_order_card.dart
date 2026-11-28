import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_price.dart';
import 'package:studyfuel/core/components/sf_status_badge.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Order list item. A `ready` order gets a thicker status-coloured border so
/// it stands out in a list.
class SfOrderCard extends StatelessWidget {
  const SfOrderCard({
    required this.orderCode,
    required this.merchantName,
    required this.itemsSummary,
    required this.totalSen,
    required this.status,
    required this.timeLabel,
    this.onTap,
    super.key,
  });

  final String orderCode;
  final String merchantName;
  final String itemsSummary;
  final int totalSen;
  final OrderStatus status;

  /// Pre-formatted time, e.g. `12:30 PM` or `Today, 12:30 PM`.
  final String timeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sf = context.sf;
    final isReady = status == OrderStatus.ready;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: SfRadius.lgAll,
        side: isReady
            ? BorderSide(color: sf.ready.bg, width: 3)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SfSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Code has priority and is never ellipsized: the badge wraps
              // below it when the width is tight.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: SfSpacing.sm,
                  runSpacing: SfSpacing.xs,
                  children: [
                    Text(
                      '#$orderCode',
                      style: SfText.tabular(
                        text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    SfStatusBadge(status: status),
                  ],
                ),
              ),
              const SizedBox(height: SfSpacing.xs),
              Text(
                merchantName,
                style: text.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                itemsSummary,
                style: text.bodyMedium?.copyWith(color: sf.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: SfSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      timeLabel,
                      style: SfText.tabular(
                        text.bodyMedium?.copyWith(color: sf.textSecondary),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: SfSpacing.sm),
                  SfPrice(sen: totalSen),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
