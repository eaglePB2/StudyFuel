import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/browse_repository.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/browse/providers/search_notifier.dart';
import 'package:studyfuel/features/browse/providers/search_state.dart';

import '../../support/browse_fixtures.dart';

typedef _Call = ({String? q, List<String> tags, int page});

/// Repo whose foods() answers from [respond]; records calls.
class _FakeRepo extends BrowseRepository {
  _FakeRepo(this.respond) : super(Dio());

  final Future<PagedResult<FoodSummary>> Function(_Call call) respond;
  final calls = <_Call>[];

  @override
  Future<PagedResult<FoodSummary>> foods({
    String? q,
    List<String> tags = const [],
    int? merchantId,
    FoodSort sort = FoodSort.popular,
    int page = 1,
    int perPage = 20,
  }) {
    final c = (q: q, tags: tags, page: page);
    calls.add(c);
    return respond(c);
  }
}

PagedResult<FoodSummary> _page(
  List<int> ids, {
  int current = 1,
  int last = 1,
}) => PagedResult(
  items: [for (final id in ids) FoodSummary.fromJson(foodSummaryJson(id: id))],
  currentPage: current,
  lastPage: last,
  perPage: 20,
  total: ids.length,
);

const _debounce = Duration(milliseconds: 20);

ProviderContainer _container(_FakeRepo repo) {
  final c = ProviderContainer(
    overrides: [
      browseRepositoryProvider.overrideWithValue(repo),
      searchDebounceProvider.overrideWithValue(_debounce),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

/// Reads the provider (starts the initial load) and waits for it.
Future<ProviderContainer> _started(_FakeRepo repo) async {
  final c = _container(repo);
  c.listen(searchProvider, (_, _) {});
  await _settle();
  return c;
}

Future<void> _settle([Duration d = const Duration(milliseconds: 60)]) =>
    Future<void>.delayed(d);

void main() {
  test('initial state loads the default popular list', () async {
    final repo = _FakeRepo((_) async => _page([1, 2]));
    final c = await _started(repo);
    final s = c.read(searchProvider);
    expect(s.status, SearchStatus.loaded);
    expect(s.items, hasLength(2));
    expect(repo.calls.single.q, '');
    expect(repo.calls.single.tags, isEmpty);
  });

  test('setQuery debounces, trims and sends only the last value', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier);
    n
      ..setQuery('n')
      ..setQuery('na')
      ..setQuery('  nasi ');
    expect(repo.calls, hasLength(1)); // only the initial load so far
    await _settle();
    expect(repo.calls, hasLength(2));
    expect(repo.calls.last.q, 'nasi');
    expect(c.read(searchProvider).query, 'nasi');
  });

  test('a 150-char query is clamped to 100 chars and loads fine', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    c.read(searchProvider.notifier).setQuery('  ${'a' * 150}');
    await _settle();
    expect(repo.calls.last.q, 'a' * 100);
    final s = c.read(searchProvider);
    expect(s.status, SearchStatus.loaded);
    expect(s.error, isNull);
  });

  test('clamping never splits a surrogate pair', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    c.read(searchProvider.notifier).setQuery('😀' * 150);
    await _settle();
    expect(repo.calls.last.q, '😀' * 100);
    expect(repo.calls.last.q!.runes.length, 100);
  });

  test('identical query is ignored', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)..setQuery('nasi');
    await _settle();
    n
      ..setQuery('nasi ')
      ..setQuery(' nasi');
    await _settle();
    expect(repo.calls, hasLength(2));
  });

  test('clearing the query reloads the default list', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)..setQuery('nasi');
    await _settle();
    n.setQuery('');
    await _settle();
    expect(repo.calls.last.q, '');
    expect(c.read(searchProvider).query, '');
  });

  test('toggleTag sends all selected slugs and toggles off', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)..toggleTag('rice');
    await _settle();
    n.toggleTag('spicy');
    await _settle();
    expect(repo.calls.last.tags, ['rice', 'spicy']);
    expect(c.read(searchProvider).selectedTags, {'rice', 'spicy'});
    n.toggleTag('rice');
    await _settle();
    expect(repo.calls.last.tags, ['spicy']);
  });

  test('loadMore appends, stops at last page, then no-ops', () async {
    final repo = _FakeRepo(
      (c) async => switch (c.page) {
        1 => _page([1, 2], last: 2),
        _ => _page([3], current: 2, last: 2),
      },
    );
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier);
    expect(c.read(searchProvider).hasMore, isTrue);
    await n.loadMore();
    var s = c.read(searchProvider);
    expect(s.items.map((e) => e.id), [1, 2, 3]);
    expect(s.page, 2);
    expect(s.hasMore, isFalse);
    expect(s.status, SearchStatus.loaded);
    await n.loadMore();
    expect(repo.calls, hasLength(2));
    s = c.read(searchProvider);
    expect(s.items, hasLength(3));
  });

  test('loadMore is a no-op while a request is running', () async {
    final gate = Completer<PagedResult<FoodSummary>>();
    final repo = _FakeRepo((c) {
      if (c.page == 1) return Future.value(_page([1], last: 3));
      return gate.future;
    });
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier);
    final first = n.loadMore();
    expect(c.read(searchProvider).status, SearchStatus.loadingMore);
    await n.loadMore();
    expect(repo.calls, hasLength(2));
    gate.complete(_page([2], current: 2, last: 3));
    await first;
    expect(c.read(searchProvider).items, hasLength(2));
  });

  test('stale response for a superseded query is ignored', () async {
    final slow = Completer<PagedResult<FoodSummary>>();
    final repo = _FakeRepo((c) {
      if (c.q == 'slow') return slow.future;
      return Future.value(_page([9]));
    });
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)..setQuery('slow');
    await _settle();
    expect(c.read(searchProvider).status, SearchStatus.loading);
    n.setQuery('fast');
    await _settle();
    expect(c.read(searchProvider).items.single.id, 9);
    slow.complete(_page([1, 2, 3]));
    await _settle();
    final s = c.read(searchProvider);
    expect(s.items.single.id, 9);
    expect(s.query, 'fast');
  });

  test('stale response after a tag toggle is ignored', () async {
    final slow = Completer<PagedResult<FoodSummary>>();
    final repo = _FakeRepo((c) {
      if (c.tags.length == 1) return slow.future;
      return Future.value(_page([9]));
    });
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)..toggleTag('a');
    await _settle();
    n.toggleTag('a');
    await _settle();
    slow.complete(_page([1, 2]));
    await _settle();
    expect(c.read(searchProvider).items.single.id, 9);
  });

  test('error then retry', () async {
    var fail = true;
    final repo = _FakeRepo((_) async {
      if (fail) throw const ApiNetworkException();
      return _page([1]);
    });
    final c = await _started(repo);
    var s = c.read(searchProvider);
    expect(s.status, SearchStatus.error);
    expect(s.error, isA<ApiNetworkException>());
    fail = false;
    await c.read(searchProvider.notifier).retry();
    s = c.read(searchProvider);
    expect(s.status, SearchStatus.loaded);
    expect(s.error, isNull);
    expect(s.items, hasLength(1));
  });

  test(
    'loadMore error keeps items; retry fetches the same next page',
    () async {
      var failMore = true;
      final repo = _FakeRepo((c) async {
        if (c.page == 1) return _page([1, 2], last: 2);
        if (failMore) throw const ApiServerException(500);
        return _page([3], current: 2, last: 2);
      });
      final c = await _started(repo);
      final n = c.read(searchProvider.notifier);
      await n.loadMore();
      var s = c.read(searchProvider);
      expect(s.status, SearchStatus.loadMoreError);
      expect(s.items, hasLength(2));
      expect(s.hasMore, isTrue);
      expect(s.error, isA<ApiServerException>());
      await n.loadMore(); // no-op until the user retries
      expect(repo.calls, hasLength(2));
      failMore = false;
      await n.retry();
      s = c.read(searchProvider);
      expect(repo.calls.last.page, 2);
      expect(s.items.map((e) => e.id), [1, 2, 3]);
      expect(s.status, SearchStatus.loaded);
    },
  );

  test('total is the server total, not the loaded count', () async {
    final repo = _FakeRepo(
      (call) async => PagedResult(
        items: [
          for (final id in call.page == 1 ? [1, 2] : [3])
            FoodSummary.fromJson(foodSummaryJson(id: id)),
        ],
        currentPage: call.page,
        lastPage: 2,
        perPage: 2,
        total: 3,
      ),
    );
    final c = await _started(repo);
    expect(c.read(searchProvider).total, 3);
    await c.read(searchProvider.notifier).loadMore();
    expect(c.read(searchProvider).total, 3);
    expect(c.read(searchProvider).items, hasLength(3));
  });

  test('clearFilters drops the query and every tag, then reloads', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)
      ..toggleTag('rice')
      ..toggleTag('spicy')
      ..setQuery('nasi');
    await _settle();
    expect(c.read(searchProvider).selectedTags, {'rice', 'spicy'});
    expect(repo.calls.last.q, 'nasi');

    n.clearFilters();
    await _settle();
    final s = c.read(searchProvider);
    expect(s.query, '');
    expect(s.selectedTags, isEmpty);
    expect(repo.calls.last.q, '');
    expect(repo.calls.last.tags, isEmpty);
    expect(s.status, SearchStatus.loaded);
  });

  test('clearFilters cancels a pending debounced query', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    final n = c.read(searchProvider.notifier)
      ..setQuery('nasi')
      ..clearFilters();
    await _settle();
    expect(repo.calls.where((c) => c.q == 'nasi'), isEmpty);
    expect(c.read(searchProvider).query, '');
    n.setQuery('nasi');
    await _settle();
    expect(repo.calls.last.q, 'nasi');
  });

  test('refresh reloads page 1', () async {
    final repo = _FakeRepo((_) async => _page([1]));
    final c = await _started(repo);
    await c.read(searchProvider.notifier).refresh();
    expect(repo.calls, hasLength(2));
    expect(repo.calls.last.page, 1);
    expect(c.read(searchProvider).status, SearchStatus.loaded);
  });
}
