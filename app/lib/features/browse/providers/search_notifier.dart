import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/browse_repository.dart';
import 'package:studyfuel/features/browse/providers/search_state.dart';

/// Debounce for typing in the search box. Override in tests.
final searchDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 350),
);

final searchProvider = NotifierProvider.autoDispose<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

class SearchNotifier extends Notifier<SearchState> {
  static const pageSize = 20;

  /// Longest `q` the API accepts (docs/api/browse-v1.md).
  static const maxQueryLength = 100;

  Timer? _timer;

  /// Latest typed query (trimmed), applied or still waiting on the debounce.
  String _typed = '';

  /// Bumped on every fresh load; a response for an older value is dropped.
  int _generation = 0;

  BrowseRepository get _repo => ref.read(browseRepositoryProvider);

  @override
  SearchState build() {
    ref.onDispose(() => _timer?.cancel());
    // Not inside build: state may not be set while building. The empty search
    // is the default popular list.
    unawaited(Future<void>.microtask(_loadFirst));
    return const SearchState();
  }

  /// Trims, ignores a repeat, and loads after the debounce.
  void setQuery(String raw) {
    var q = raw.trim();
    // Contract: q is at most 100 characters. Cut by code point so a surrogate
    // pair is never split.
    final runes = q.runes;
    if (runes.length > maxQueryLength) {
      q = String.fromCharCodes(runes.take(maxQueryLength)).trim();
    }
    if (q == _typed) return;
    _typed = q;
    _timer?.cancel();
    _timer = Timer(ref.read(searchDebounceProvider), () {
      _timer = null;
      unawaited(_loadFirst());
    });
  }

  /// Adds or removes a tag slug and reloads at once.
  void toggleTag(String slug) {
    final tags = {...state.selectedTags};
    if (!tags.remove(slug)) tags.add(slug);
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(selectedTags: tags);
    unawaited(_loadFirst());
  }

  /// Drops the query and every selected tag and reloads at once.
  void clearFilters() {
    _timer?.cancel();
    _timer = null;
    _typed = '';
    state = state.copyWith(selectedTags: const <String>{});
    unawaited(_loadFirst());
  }

  /// Reloads page 1 for the current query and tags (pull to refresh).
  Future<void> refresh() {
    _timer?.cancel();
    _timer = null;
    return _loadFirst();
  }

  /// Next page. No-op when there is none or a request is running.
  Future<void> loadMore() async {
    if (!state.hasMore || state.status != SearchStatus.loaded) return;
    await _fetchMore();
  }

  /// After an error: reloads page 1, or the failed next page.
  Future<void> retry() async {
    if (state.status == SearchStatus.loadMoreError) {
      await _fetchMore();
    } else if (state.status == SearchStatus.error) {
      await _loadFirst();
    }
  }

  Future<void> _loadFirst() async {
    final gen = ++_generation;
    final query = _typed;
    final tags = state.selectedTags;
    state = state.copyWith(
      query: query,
      items: const [],
      page: 0,
      hasMore: false,
      total: 0,
      status: SearchStatus.loading,
      clearError: true,
    );
    try {
      final r = await _repo.foods(
        q: query,
        tags: tags.toList(),
        perPage: pageSize,
      );
      if (!_current(gen)) return;
      state = state.copyWith(
        items: r.items,
        page: r.currentPage,
        hasMore: r.hasMore,
        total: r.total,
        status: SearchStatus.loaded,
      );
    } on Object catch (e) {
      if (!_current(gen)) return;
      state = state.copyWith(
        status: SearchStatus.error,
        error: ApiException.of(e),
      );
    }
  }

  Future<void> _fetchMore() async {
    final gen = _generation;
    state = state.copyWith(
      status: SearchStatus.loadingMore,
      clearError: true,
    );
    try {
      final r = await _repo.foods(
        q: state.query,
        tags: state.selectedTags.toList(),
        page: state.page + 1,
        perPage: pageSize,
      );
      if (!_current(gen)) return;
      state = state.copyWith(
        items: [...state.items, ...r.items],
        page: r.currentPage,
        hasMore: r.hasMore,
        total: r.total,
        status: SearchStatus.loaded,
      );
    } on Object catch (e) {
      if (!_current(gen)) return;
      state = state.copyWith(
        status: SearchStatus.loadMoreError,
        error: ApiException.of(e),
      );
    }
  }

  bool _current(int gen) => ref.mounted && gen == _generation;
}
