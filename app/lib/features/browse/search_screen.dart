import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_back_button.dart';
import 'package:studyfuel/features/browse/browse_error_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/browse/food_summary_card.dart';
import 'package:studyfuel/features/browse/providers/search_notifier.dart';
import 'package:studyfuel/features/browse/providers/search_state.dart';
import 'package:studyfuel/features/browse/search_tags_section.dart';

/// Search by keyword and popular tags, with infinite scroll. With nothing
/// typed it shows the default popular list.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  /// Load the next page when scrolled past this share of the list.
  static const _loadMoreAt = 0.8;

  final _scroll = ScrollController();
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_maybeLoadMore)
      ..dispose();
    _text.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    // A list that does not fill the screen cannot scroll, so also load then.
    if (p.maxScrollExtent <= 0 || p.pixels >= p.maxScrollExtent * _loadMoreAt) {
      unawaited(ref.read(searchProvider.notifier).loadMore());
    }
  }

  void _clearFilters() {
    _text.clear();
    ref.read(searchProvider.notifier).clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    ref.listen(searchProvider, (prev, next) {
      if (prev?.items.length != next.items.length) {
        SchedulerBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
      }
    });
    final hasResults = state.items.isNotEmpty;
    final firstLoad =
        !hasResults &&
        (state.status == SearchStatus.initial ||
            state.status == SearchStatus.loading);
    final failed = !hasResults && state.status == SearchStatus.error;
    final empty = !hasResults && state.status == SearchStatus.loaded;
    final textTheme = Theme.of(context).textTheme;

    final header = <Widget>[
      SfSearchBar(
        controller: _text,
        autofocus: true,
        inputFormatters: [
          LengthLimitingTextInputFormatter(SearchNotifier.maxQueryLength),
        ],
        onChanged: notifier.setQuery,
      ),
      const SizedBox(height: SfSpacing.lg),
      const SearchTagsSection(),
      const SizedBox(height: SfSpacing.md),
    ];
    final Widget? body = firstLoad
        ? const BrowseLoading(
            label: 'Loading results',
            child: Column(
              children: [
                SfSkeleton.box(height: 112),
                SizedBox(height: SfSpacing.sm),
                SfSkeleton.box(height: 112),
                SizedBox(height: SfSpacing.sm),
                SfSkeleton.box(height: 112),
              ],
            ),
          )
        : failed
        ? BrowseErrorView(error: state.error!, onRetry: notifier.retry)
        : empty
        ? SfEmptyState(
            icon: Icons.search_off,
            title: 'No food found',
            message: 'Try a different word or fewer tags.',
            actionLabel: 'Clear filters',
            onAction: _clearFilters,
          )
        : null;

    final count = hasResults || empty ? state.total : null;
    final footer = switch (state.status) {
      SearchStatus.loadingMore => const _LoadingMore(),
      SearchStatus.loadMoreError when state.error != null => BrowseSectionError(
        error: state.error!,
        onRetry: notifier.retry,
      ),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        leading: const BrowseBackButton(),
        title: const Text('Search'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: notifier.refresh,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SfSizes.maxContentWidth,
              ),
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(SfSpacing.lg),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        // Not a recycled builder item: the search field keeps
                        // its focus and state.
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: header,
                          ),
                        ),
                        if (count != null && hasResults)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                bottom: SfSpacing.sm,
                              ),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  count == 1 ? '1 result' : '$count results',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: context.sf.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (body != null) SliverToBoxAdapter(child: body),
                        SliverList.builder(
                          itemCount: state.items.length,
                          itemBuilder: (context, i) =>
                              FoodSummaryCard(food: state.items[i]),
                        ),
                        if (footer != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: SfSpacing.sm),
                              child: footer,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingMore extends StatelessWidget {
  const _LoadingMore();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(SfSpacing.lg),
    child: Center(
      child: CircularProgressIndicator(semanticsLabel: 'Loading more results'),
    ),
  );
}
