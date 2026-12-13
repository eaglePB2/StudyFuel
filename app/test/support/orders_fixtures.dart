import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';

import 'checkout_fixtures.dart';
import 'fakes.dart';

Map<String, dynamic> orderSummaryJson({
  int id = 501,
  String status = 'ready',
  String? collectedAt,
  String? pickupAt,
}) => {
  'id': id,
  'code': 'SF-7K3Q9P',
  'status': status,
  'merchant': {'id': 3, 'name': 'Kopi Corner (demo)'},
  'items_summary': '2× Nasi Lemak Ayam, 1× Teh Tarik',
  'item_count': 3,
  'total_sen': 1950,
  'paid_at': '2026-12-01T09:01:10+08:00',
  'ready_at': '2026-12-01T09:31:10+08:00',
  'collected_at': collectedAt,
  'pickup_at': pickupAt,
};

Map<String, dynamic> pageJson(
  List<Map<String, dynamic>> data, {
  int page = 1,
  int last = 1,
}) => {
  'data': data,
  'meta': {
    'current_page': page,
    'last_page': last,
    'per_page': 15,
    'total': data.length,
  },
};

Map<String, dynamic> ratingJson({int stars = 4}) => {
  'stars': stars,
  'comment': 'Sambal was great',
  'updated_at': '2026-12-01T10:00:00+08:00',
};

Map<String, dynamic> orderDetailJson({
  String status = 'ready',
  String? pickupToken = 'tok43',
  Map<String, dynamic>? rating,
  String? pickupAt,
}) => {
  ...orderJson(
    status: status,
    paidAt: '2026-12-01T09:01:10+08:00',
    pickupAt: pickupAt,
  ),
  'pickup_token': pickupToken,
  'status_times': {
    'paid': '2026-12-01T09:01:10+08:00',
    'preparing': '2026-12-01T09:10:00+08:00',
    'ready': null,
    'collected': null,
  },
  'items': [
    {
      'id': 9001,
      'food_id': 41,
      'name': 'Nasi Lemak Ayam',
      'unit_price_sen': 850,
      'quantity': 2,
      'line_total_sen': 1700,
      'rating': rating,
    },
  ],
  'can_rate': status == 'collected',
};

Map<String, dynamic> reviewJson({int id = 77}) => {
  'id': id,
  'stars': 5,
  'comment': 'Crispy and hot',
  'reviewer': 'Aina R.',
  'created_at': '2026-12-01T09:00:00+08:00',
  'updated_at': '2026-12-01T09:30:00+08:00',
};

OrdersRepository ordersRepo(FakeAdapter adapter) => OrdersRepository(
  createApiClient(
    baseUrl: 'http://test/api',
    tokenStore: InMemoryTokenStore(),
    adapter: adapter,
  ),
);
