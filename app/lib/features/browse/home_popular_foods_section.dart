import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';
import 'package:studyfuel/features/browse/food_summary_card.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// "Popular foods" list: top 5 from the server.
class HomePopularFoodsSection extends ConsumerWidget {
  const HomePopularFoodsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrowseAsyncView<List<FoodSummary>>(
      value: ref.watch(popularFoodsProvider),
      loading: const BrowseLoading(
        label: 'Loading popular foods',
        child: Column(
          children: [
            SfSkeleton.box(height: 112),
            SizedBox(height: SfSpacing.sm),
            SfSkeleton.box(height: 112),
            SizedBox(height: SfSpacing.sm),
            SfSkeleton.box(height: 112),
          ],
        ),
      ),
      error: (e) => BrowseSectionError(
        error: e,
        onRetry: () => ref.invalidate(popularFoodsProvider),
      ),
      data: (foods) {
        if (foods.isEmpty) {
          return Text(
            'No food to show yet.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: context.sf.textSecondary),
          );
        }
        return Column(
          children: [for (final f in foods) FoodSummaryCard(food: f)],
        );
      },
    );
  }
}
