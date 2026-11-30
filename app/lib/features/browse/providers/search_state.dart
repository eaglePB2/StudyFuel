import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';

enum SearchStatus { initial, loading, loaded, loadingMore, error, loadMoreError }

class SearchState {
  const SearchState({
    this.query = '',
    this.selectedTags = const <String>{},
    this.items = const <FoodSummary>[],
    this.page = 0,
    this.hasMore = false,
    this.total = 0,
    this.status = SearchStatus.initial,
    this.error,
  });

  /// Trimmed query the current results are for.
  final String query;

  /// Tag slugs, any-match.
  final Set<String> selectedTags;
  final List<FoodSummary> items;

  /// Last page loaded (0 = none yet).
  final int page;
  final bool hasMore;

  /// Matching foods on the server (all pages).
  final int total;
  final SearchStatus status;
  final ApiException? error;

  SearchState copyWith({
    String? query,
    Set<String>? selectedTags,
    List<FoodSummary>? items,
    int? page,
    bool? hasMore,
    int? total,
    SearchStatus? status,
    ApiException? error,
    bool clearError = false,
  }) => SearchState(
    query: query ?? this.query,
    selectedTags: selectedTags ?? this.selectedTags,
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    total: total ?? this.total,
    status: status ?? this.status,
    error: clearError ? null : (error ?? this.error),
  );
}
