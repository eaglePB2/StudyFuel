import 'package:dio/dio.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/browse/data/browse_repository.dart';

import 'auth_fixtures.dart' show jsonResponse;
import 'fakes.dart';

Map<String, dynamic> merchantSummaryJson({
  int id = 3,
  String name = 'Kopi Corner (demo)',
  bool open = true,
  bool paused = false,
  String? pausedUntil,
  List<String> tags = const ['coffee', 'breakfast'],
  String? imageUrl,
}) => {
  'id': id,
  'name': name,
  'image_url': imageUrl,
  'tags': tags,
  'is_open_now': open && !paused,
  'is_paused': paused,
  'paused_until': pausedUntil,
};

Map<String, dynamic> merchantJson({
  bool open = true,
  bool paused = false,
  String? pausedUntil,
  String? description = 'Coffee and toast',
  String? address = 'Block B, ground floor',
  String? phone = '',
  String? email,
  List<Map<String, dynamic>>? hours,
}) => {
  ...merchantSummaryJson(open: open, paused: paused, pausedUntil: pausedUntil),
  'description': description,
  'address': address,
  'phone': phone,
  'email': email,
  'hours':
      hours ??
      [
        {
          'weekday': 1,
          'opens_at': '08:00',
          'closes_at': '17:00',
          'break_starts_at': '13:00',
          'break_ends_at': '14:00',
        },
        {
          'weekday': 2,
          'opens_at': '08:00',
          'closes_at': '17:00',
          'break_starts_at': null,
          'break_ends_at': null,
        },
      ],
};

Map<String, dynamic> foodSummaryJson({
  int id = 41,
  Object? rating = const {'average': 4.5, 'count': 12},
  Object? price = 850,
  bool available = true,
  String? imageUrl,
}) => {
  'id': id,
  'name': 'Nasi Lemak $id',
  'price_sen': price,
  'image_url': imageUrl,
  'available': available,
  'rating': rating,
  'merchant': {'id': 3, 'name': 'Kopi Corner (demo)'},
};

Map<String, dynamic> foodJson({
  Object? rating = const {'average': 4.5, 'count': 12},
  bool available = true,
  bool merchantOpen = true,
  bool merchantPaused = false,
  String? merchantPausedUntil,
  String? description = 'Spicy',
  String? imageUrl,
}) => {
  ...foodSummaryJson(rating: rating, available: available, imageUrl: imageUrl),
  'description': description,
  'tags': ['rice'],
  'stock': available ? 4 : 0,
  'merchant': merchantSummaryJson(
    open: merchantOpen,
    paused: merchantPaused,
    pausedUntil: merchantPausedUntil,
  ),
};

Map<String, dynamic> pageJson(
  List<Map<String, dynamic>> data, {
  int current = 1,
  int last = 1,
  int perPage = 20,
  int? total,
}) => {
  'data': data,
  'meta': {
    'current_page': current,
    'last_page': last,
    'per_page': perPage,
    'total': total ?? data.length,
  },
  'links': <String, dynamic>{},
};

BrowseRepository browseRepo(FakeAdapter adapter) => BrowseRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);

/// Builds the Dio-backed repository for provider tests.
Dio browseDio(FakeAdapter adapter) => createApiClient(
  baseUrl: 'http://test/api',
  tokenStore: InMemoryTokenStore(),
  adapter: adapter,
);

/// `METHOD /path` routes for the browse endpoints (plus empty food reviews) with small happy-path
/// data. Spread into a map and override single entries per test.
Map<String, ResponseBody Function(RequestOptions o)> browseRoutes() => {
  'GET /v1/merchants': (_) => jsonResponse(200, {
    'data': [
      merchantSummaryJson(),
      merchantSummaryJson(id: 4, name: 'Teh Stall (demo)', open: false),
    ],
  }),
  'GET /v1/merchants/3': (_) => jsonResponse(200, {'data': merchantJson()}),
  'GET /v1/foods': (_) => jsonResponse(
    200,
    pageJson([foodSummaryJson(), foodSummaryJson(id: 42, rating: null)]),
  ),
  'GET /v1/foods/41': (_) => jsonResponse(200, {'data': foodJson()}),
  'GET /v1/foods/41/reviews': (_) => jsonResponse(200, pageJson([])),
  'GET /v1/tags/popular': (_) => jsonResponse(200, {
    'data': [
      {'slug': 'rice', 'name': 'rice', 'food_count': 7},
      {'slug': 'coffee', 'name': 'coffee', 'food_count': 5},
    ],
  }),
};
