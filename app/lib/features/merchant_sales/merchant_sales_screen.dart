import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_dashboard.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/partner_sales_messages.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';
import 'package:studyfuel/features/merchant_sales/widgets/busiest_hours.dart';
import 'package:studyfuel/features/merchant_sales/widgets/export_action.dart';
import 'package:studyfuel/features/merchant_sales/widgets/recent_reviews_section.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_chart_card.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_rating_card.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_skeleton.dart';
import 'package:studyfuel/features/merchant_sales/widgets/sales_stat_grid.dart';
import 'package:studyfuel/features/merchant_sales/widgets/top_foods_card.dart';

/// Stall Sales tab: range control on top, then totals, revenue chart, busiest
/// hours, top foods, rating and recent reviews. Fetches on open, each time the
/// tab is selected (see the shell), on a range change and on pull-to-refresh;
/// never on a timer.
class MerchantSalesScreen extends ConsumerWidget {
  const MerchantSalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(salesRangeProvider);
    final provider = salesDashboardProvider(range);
    final async = ref.watch(provider);
    final data = async.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales'),
        actions: [ExportAction(range: range)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SfSpacing.lg,
              SfSpacing.sm,
              SfSpacing.lg,
              SfSpacing.sm,
            ),
            child: SfRangeControl(
              semanticLabel: 'Sales range',
              labels: [for (final r in SalesRange.values) r.label],
              selected: range.index,
              onChanged: (i) => ref
                  .read(salesRangeProvider.notifier)
                  .select(SalesRange.values[i]),
            ),
          ),
          Expanded(
            child: data != null
                ? RefreshIndicator(
                    onRefresh: () async {
                      try {
                        ref.invalidate(provider);
                        await ref.read(provider.future);
                      } on Object {
                        // The screen shows the failure; keep the old data.
                      }
                    },
                    child: _Content(
                      data: data,
                      range: range,
                      offline: async.hasError,
                    ),
                  )
                : async.hasError
                ? SfErrorState(
                    message: PartnerSalesMessages.messageFor(
                      ApiException.of(async.error!),
                    ),
                    onRetry: () => ref.invalidate(provider),
                  )
                : const SalesSkeleton(),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.data,
    required this.range,
    required this.offline,
  });

  final SalesDashboard data;
  final SalesRange range;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: SfSpacing.lg);
    final hasRating = data.allTime.count > 0 || data.rating.count > 0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            SfSpacing.lg,
            SfSpacing.sm,
            SfSpacing.lg,
            SfSpacing.xl,
          ),
          children: [
            if (offline) ...[
              const SfInlineBanner(
                message: 'Could not refresh. Showing the last numbers.',
                variant: SfBannerVariant.info,
              ),
              gap,
            ],
            if (data.hasSales) ...[
              SalesStatGrid(data: data, range: range),
              gap,
              SalesChartCard(data: data, range: range),
              if (!range.isHourly) ...[gap, BusiestHours(byHour: data.byHour)],
              gap,
              TopFoodsCard(foods: data.topFoods),
            ] else
              SizedBox(
                height: 280,
                child: SfEmptyState(
                  icon: Icons.bar_chart,
                  title: range.emptyTitle,
                  message: 'Paid orders show up here as they come in.',
                ),
              ),
            if (hasRating) ...[gap, SalesRatingCard(data: data, range: range)],
            if (data.recentReviews.isNotEmpty) ...[
              gap,
              RecentReviewsSection(reviews: data.recentReviews),
            ],
          ],
        ),
      ),
    );
  }
}
