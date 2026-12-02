import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';

enum PagedStatus { loading, loaded, loadingMore, error, loadMoreError }

class PagedState<T> {
  const PagedState({
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.status = PagedStatus.loading,
    this.error,
  });

  final List<T> items;
  final int page;
  final bool hasMore;
  final PagedStatus status;
  final ApiException? error;

  PagedState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    PagedStatus? status,
    ApiException? error,
    bool clearError = false,
  }) => PagedState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    status: status ?? this.status,
    error: clearError ? null : (error ?? this.error),
  );
}

/// A server-paginated list: first page on build, [loadMore], silent
/// [refresh] (keeps the rows on screen; safe to call from a poll).
abstract class PagedNotifier<T> extends Notifier<PagedState<T>> {
  /// Bumped on every refresh; a response for an older value is dropped.
  int _generation = 0;

  Future<PagedResult<T>> fetch(int page);

  @override
  PagedState<T> build() {
    // Not inside build: state may not be set while building.
    unawaited(Future<void>.microtask(refresh));
    return PagedState<T>();
  }

  /// Reloads page 1. A failure keeps existing rows and records [error].
  Future<void> refresh() async {
    final gen = ++_generation;
    // A silent poll of an empty list must not flash the skeleton or an error.
    final firstLoad = state.items.isEmpty && state.status != PagedStatus.loaded;
    if (firstLoad) {
      state = state.copyWith(status: PagedStatus.loading, clearError: true);
    }
    try {
      final r = await fetch(1);
      if (!_current(gen)) return;
      state = PagedState(
        items: r.items,
        page: r.currentPage,
        hasMore: r.hasMore,
        status: PagedStatus.loaded,
      );
    } on Object catch (e) {
      if (!_current(gen)) return;
      state = state.copyWith(
        status: firstLoad ? PagedStatus.error : PagedStatus.loaded,
        error: ApiException.of(e),
      );
    }
  }

  /// Quiet refresh for a timer: re-fetches every loaded page in place, so
  /// pagination stays and a failure shows nothing. Falls back to [refresh]
  /// unless rows are loaded.
  Future<void> poll() async {
    if (state.status != PagedStatus.loaded) return refresh();
    final gen = _generation;
    final pages = state.page;
    try {
      final items = <T>[];
      late PagedResult<T> last;
      for (var p = 1; p <= pages; p++) {
        last = await fetch(p);
        items.addAll(last.items);
      }
      // Dropped if a refresh or loadMore changed the list meanwhile.
      if (!_current(gen) ||
          state.status != PagedStatus.loaded ||
          state.page != pages) {
        return;
      }
      state = PagedState(
        items: items,
        page: last.currentPage,
        hasMore: last.hasMore,
        status: PagedStatus.loaded,
      );
    } on Object catch (e) {
      // Keep the rows, record the failure (a screen may show "offline"); the
      // next successful poll builds a fresh state and so clears it.
      if (_current(gen) && state.status == PagedStatus.loaded) {
        state = state.copyWith(error: ApiException.of(e));
      }
    }
  }

  /// Next page. No-op when there is none or a request is running.
  Future<void> loadMore() async {
    if (!state.hasMore || state.status != PagedStatus.loaded) return;
    await _fetchMore();
  }

  /// After an error: reloads page 1, or the failed next page.
  Future<void> retry() => state.status == PagedStatus.loadMoreError
      ? _fetchMore()
      : refresh();

  Future<void> _fetchMore() async {
    final gen = _generation;
    state = state.copyWith(status: PagedStatus.loadingMore, clearError: true);
    try {
      final r = await fetch(state.page + 1);
      if (!_current(gen)) return;
      state = PagedState(
        items: [...state.items, ...r.items],
        page: r.currentPage,
        hasMore: r.hasMore,
        status: PagedStatus.loaded,
      );
    } on Object catch (e) {
      if (!_current(gen)) return;
      state = state.copyWith(
        status: PagedStatus.loadMoreError,
        error: ApiException.of(e),
      );
    }
  }

  bool _current(int gen) => ref.mounted && gen == _generation;
}
