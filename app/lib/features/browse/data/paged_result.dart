import 'package:studyfuel/features/browse/data/json_read.dart';

class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  /// Reads `{data: [...], meta: {...}}`.
  factory PagedResult.fromJson(Object? json, T Function(Object? e) item) {
    final m = asMap(json, 'page');
    final meta = m.obj('meta');
    return PagedResult(
      items: m.list('data', item),
      currentPage: meta.req<num>('current_page').toInt(),
      lastPage: meta.req<num>('last_page').toInt(),
      perPage: meta.req<num>('per_page').toInt(),
      total: meta.req<num>('total').toInt(),
    );
  }

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}
