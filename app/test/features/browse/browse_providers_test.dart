import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

import '../../support/auth_fixtures.dart';
import '../../support/browse_fixtures.dart';
import '../../support/fakes.dart';

ProviderContainer _container(FakeAdapter adapter) {
  final c = ProviderContainer(
    overrides: [dioProvider.overrideWithValue(browseDio(adapter))],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('merchantsProvider loads the list', () async {
    final c = _container(
      FakeAdapter.json(200, {
        'data': [merchantSummaryJson()],
      }),
    );
    expect(await c.read(merchantsProvider.future), hasLength(1));
  });

  test('merchantDetailProvider requests the id', () async {
    final adapter = FakeAdapter.json(200, {'data': merchantJson()});
    final c = _container(adapter);
    final m = await c.read(merchantDetailProvider(3).future);
    expect(m.id, 3);
    expect(adapter.requests.single.path, '/v1/merchants/3');
  });

  test('foodDetailProvider requests the id', () async {
    final adapter = FakeAdapter.json(200, {'data': foodJson()});
    final c = _container(adapter);
    await c.read(foodDetailProvider(41).future);
    expect(adapter.requests.single.path, '/v1/foods/41');
  });

  test('popularFoodsProvider: sort popular, per_page 5, returns items', () async {
    final adapter = FakeAdapter.json(200, pageJson([foodSummaryJson()]));
    final items = await _container(adapter).read(popularFoodsProvider.future);
    expect(items, hasLength(1));
    final q = adapter.requests.single.queryParameters;
    expect(q['sort'], 'popular');
    expect(q['per_page'], 5);
    expect(q.containsKey('merchant_id'), isFalse);
  });

  test('merchantFoodsProvider: merchant_id, sort name, per_page 50', () async {
    final adapter = FakeAdapter.json(200, pageJson([foodSummaryJson()]));
    await _container(adapter).read(merchantFoodsProvider(3).future);
    final q = adapter.requests.single.queryParameters;
    expect(q['merchant_id'], 3);
    expect(q['sort'], 'name');
    expect(q['per_page'], 50);
  });

  test('popularTagsProvider loads tags', () async {
    final adapter = FakeAdapter.json(200, {
      'data': [
        {'slug': 'rice', 'name': 'rice', 'food_count': 7},
      ],
    });
    final tags = await _container(adapter).read(popularTagsProvider.future);
    expect(tags.single.slug, 'rice');
    expect(adapter.requests.single.path, '/v1/tags/popular');
  });

  test('errors surface as ApiException in the future', () async {
    final c = _container(offlineAdapter());
    await expectLater(
      c.read(merchantsProvider.future),
      throwsA(isA<ApiNetworkException>()),
    );
  });
}
