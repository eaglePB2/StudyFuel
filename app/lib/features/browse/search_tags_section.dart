import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/browse/data/tag.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';
import 'package:studyfuel/features/browse/providers/search_notifier.dart';

/// Popular tags as multi-select chips (a food matching ANY selected tag is
/// listed). Selected chips are filled and show a check, not colour alone.
class SearchTagsSection extends ConsumerWidget {
  const SearchTagsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(searchProvider.select((s) => s.selectedTags));
    return BrowseAsyncView<List<Tag>>(
      value: ref.watch(popularTagsProvider),
      loading: const BrowseLoading(
        label: 'Loading tags',
        child: Wrap(
          spacing: SfSpacing.sm,
          runSpacing: SfSpacing.sm,
          children: [
            SfSkeleton.box(height: 32, width: 72, radius: 16),
            SfSkeleton.box(height: 32, width: 88, radius: 16),
            SfSkeleton.box(height: 32, width: 64, radius: 16),
          ],
        ),
      ),
      error: (e) => BrowseSectionError(
        error: e,
        onRetry: () => ref.invalidate(popularTagsProvider),
      ),
      data: (tags) {
        if (tags.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SfSectionHeader(title: 'Popular tags'),
            Wrap(
              spacing: SfSpacing.sm,
              runSpacing: SfSpacing.xs,
              children: [
                for (final t in tags)
                  SfChip(
                    label: t.name,
                    selected: selected.contains(t.slug),
                    onSelected: (_) =>
                        ref.read(searchProvider.notifier).toggleTag(t.slug),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
