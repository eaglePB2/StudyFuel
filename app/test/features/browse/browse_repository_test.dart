import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';
import 'package:studyfuel/features/browse/data/browse_repository.dart';

import '../../support/auth_fixtures.dart' show offlineAdapter;
import '../../support/browse_fixtures.dart';
import '../../support/fakes.dart';

const _copy = 'Unexpected response from the server. Please try again.';

Future<ApiException> _fails(Future<Object?> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    return e;
  }
  fail('expected an ApiException');
}

void main() {
  group('merchants', () {
    test('GET /v1/merchants parses summaries', () async {
      final adapter = FakeAdapter.json(200, {
        'data': [merchantSummaryJson(), merchantSummaryJson(id: 4, open: false)],
      });
      final list = await browseRepo(adapter).merchants();
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/v1/merchants');
      expect(list, hasLength(2));
      expect(list.first.name, 'Kopi Corner (demo)');
      expect(list.first.imageUrl, isNull);
      expect(list.first.tags, ['coffee', 'breakfast']);
      expect(list.first.isOpenNow, isTrue);
      expect(list.last.isOpenNow, isFalse);
    });

    test('empty list is fine', () async {
      final r = await browseRepo(
        FakeAdapter.json(200, {'data': <Object>[]}),
      ).merchants();
      expect(r, isEmpty);
    });
  });

  group('merchant', () {
    test('parses detail, blank contact -> null, hours with null break', () async {
      final adapter = FakeAdapter.json(200, {'data': merchantJson()});
      final m = await browseRepo(adapter).merchant(3);
      expect(adapter.requests.single.path, '/v1/merchants/3');
      expect(m.id, 3);
      expect(m.address, 'Block B, ground floor');
      expect(m.phone, isNull);
      expect(m.email, isNull);
      expect(m.hours, hasLength(2));
      expect(m.hours.first.weekday, 1);
      expect(m.hours.first.breakStartsAt, '13:00');
      expect(m.hours.last.opensAt, '08:00');
      expect(m.hours.last.breakStartsAt, isNull);
      expect(m.hours.last.breakEndsAt, isNull);
    });

    test('404 not_found', () async {
      final e = await _fails(
        () => browseRepo(
          FakeAdapter.json(404, {'message': 'Not found.', 'code': 'not_found'}),
        ).merchant(9),
      );
      expect(e.code, 'not_found');
      expect(isNotFound(e), isTrue);
    });
  });

  group('foods', () {
    test('default query: sort, page, per_page only', () async {
      final adapter = FakeAdapter.json(200, pageJson([foodSummaryJson()]));
      await browseRepo(adapter).foods();
      final req = adapter.requests.single;
      expect(req.path, '/v1/foods');
      expect(req.queryParameters, {
        'sort': 'popular',
        'page': 1,
        'per_page': 20,
      });
    });

    test('q trimmed, tags[] repeated, merchant_id, sort, page', () async {
      final adapter = FakeAdapter.json(200, pageJson([foodSummaryJson()]));
      await browseRepo(adapter).foods(
        q: '  nasi ',
        tags: ['rice', 'spicy'],
        merchantId: 3,
        sort: FoodSort.price,
        page: 2,
        perPage: 5,
      );
      final req = adapter.requests.single;
      expect(req.queryParameters['q'], 'nasi');
      expect(req.queryParameters['merchant_id'], 3);
      expect(req.queryParameters['sort'], 'price');
      expect(req.queryParameters['page'], 2);
      expect(req.queryParameters['per_page'], 5);
      final uri = req.uri.toString();
      expect(Uri.decodeFull(uri), contains('tags[]=rice&tags[]=spicy'));
    });

    test('blank q omitted', () async {
      final adapter = FakeAdapter.json(200, pageJson([]));
      await browseRepo(adapter).foods(q: '   ');
      expect(adapter.requests.single.queryParameters.containsKey('q'), isFalse);
    });

    test('parses items, rating null, int rating average, meta', () async {
      final adapter = FakeAdapter.json(
        200,
        pageJson(
          [
            foodSummaryJson(),
            foodSummaryJson(id: 42, rating: null),
            foodSummaryJson(id: 43, rating: {'average': 4, 'count': 2}),
          ],
          current: 2,
          last: 3,
          perPage: 3,
          total: 8,
        ),
      );
      final p = await browseRepo(adapter).foods(page: 2, perPage: 3);
      expect(p.items, hasLength(3));
      expect(p.items[0].priceSen, 850);
      expect(p.items[0].rating?.average, 4.5);
      expect(p.items[0].rating?.count, 12);
      expect(p.items[0].merchant.name, 'Kopi Corner (demo)');
      expect(p.items[0].available, isTrue);
      expect(p.items[1].rating, isNull);
      expect(p.items[2].rating?.average, 4.0);
      expect(
        (p.currentPage, p.lastPage, p.perPage, p.total),
        (2, 3, 3, 8),
      );
      expect(p.hasMore, isTrue);
    });

    test('last page has no more', () async {
      final p = await browseRepo(
        FakeAdapter.json(200, pageJson([], current: 3, last: 3)),
      ).foods();
      expect(p.hasMore, isFalse);
    });
  });

  group('food', () {
    test('parses detail with full merchant summary', () async {
      final adapter = FakeAdapter.json(200, {'data': foodJson()});
      final f = await browseRepo(adapter).food(41);
      expect(adapter.requests.single.path, '/v1/foods/41');
      expect(f.description, 'Spicy');
      expect(f.tags, ['rice']);
      expect(f.stock, 4);
      expect(f.merchant.isOpenNow, isTrue);
      expect(f.merchant.id, 3);
    });

    test('404 not_found', () async {
      final e = await _fails(
        () => browseRepo(
          FakeAdapter.json(404, {'message': 'x', 'code': 'not_found'}),
        ).food(1),
      );
      expect(e.code, 'not_found');
    });
  });

  group('popularTags', () {
    test('parses tags', () async {
      final adapter = FakeAdapter.json(200, {
        'data': [
          {'slug': 'rice', 'name': 'rice', 'food_count': 7},
        ],
      });
      final t = await browseRepo(adapter).popularTags();
      expect(adapter.requests.single.path, '/v1/tags/popular');
      expect(t.single.slug, 'rice');
      expect(t.single.foodCount, 7);
    });
  });

  group('errors', () {
    test('offline -> ApiNetworkException', () async {
      final e = await _fails(() => browseRepo(offlineAdapter()).merchants());
      expect(e, isA<ApiNetworkException>());
    });

    test('500 -> ApiServerException', () async {
      final e = await _fails(
        () => browseRepo(FakeAdapter.json(500, {})).foods(),
      );
      expect(e, isA<ApiServerException>());
    });

    test('403 email_unverified keeps code', () async {
      final e = await _fails(
        () => browseRepo(
          FakeAdapter.json(403, {'message': 'm', 'code': 'email_unverified'}),
        ).merchants(),
      );
      expect(e, isA<ApiForbiddenException>());
      expect(e.code, 'email_unverified');
    });

    final malformed = <String, (Object?, Future<Object?> Function(BrowseRepository))>{
      'merchants: missing data': (
        <String, dynamic>{},
        (r) => r.merchants(),
      ),
      'merchants: data not a list': (
        {'data': 'x'},
        (r) => r.merchants(),
      ),
      'merchants: tags wrong type': (
        {
          'data': [
            {...merchantSummaryJson(), 'tags': 'coffee'},
          ],
        },
        (r) => r.merchants(),
      ),
      'merchant: is_open_now string': (
        {
          'data': {...merchantJson(), 'is_open_now': 'yes'},
        },
        (r) => r.merchant(3),
      ),
      'merchant: hours missing': (
        {
          'data': {...merchantJson()}..remove('hours'),
        },
        (r) => r.merchant(3),
      ),
      'foods: price as string': (
        pageJson([foodSummaryJson(price: '850')]),
        (r) => r.foods(),
      ),
      'foods: meta missing': (
        {
          'data': [foodSummaryJson()],
        },
        (r) => r.foods(),
      ),
      'foods: data not a list': (
        {'data': <String, dynamic>{}, 'meta': pageJson([])['meta']},
        (r) => r.foods(),
      ),
      'foods: rating wrong type': (
        pageJson([foodSummaryJson(rating: 'high')]),
        (r) => r.foods(),
      ),
      'food: missing data': (
        <String, dynamic>{},
        (r) => r.food(1),
      ),
      'food: stock wrong type': (
        {
          'data': {...foodJson(), 'stock': '4'},
        },
        (r) => r.food(1),
      ),
      'tags: food_count missing': (
        {
          'data': [
            {'slug': 'a', 'name': 'a'},
          ],
        },
        (r) => r.popularTags(),
      ),
      'tags: body is a list': (
        <Object>[],
        (r) => r.popularTags(),
      ),
    };
    malformed.forEach((name, c) {
      test('malformed $name -> ApiUnknownException', () async {
        final e = await _fails(() => c.$2(browseRepo(FakeAdapter.json(200, c.$1))));
        expect(e, isA<ApiUnknownException>());
        expect(e.message, _copy);
      });
    });
  });
}
