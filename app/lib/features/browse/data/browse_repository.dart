import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/food.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/merchant.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/data/paged_result.dart';
import 'package:studyfuel/features/browse/data/tag.dart';

final browseRepositoryProvider = Provider<BrowseRepository>(
  (ref) => BrowseRepository(ref.watch(dioProvider)),
);

enum FoodSort { popular, name, price }

/// The 5 endpoints of docs/api/browse-v1.md. Every failure is thrown as an
/// [ApiException].
class BrowseRepository {
  const BrowseRepository(this._dio);

  static const _base = '/v1';

  final Dio _dio;

  Future<List<MerchantSummary>> merchants() => _send(
    () => _dio.get<dynamic>('$_base/merchants'),
    (b) => asMap(b).list('data', MerchantSummary.fromJson),
  );

  Future<Merchant> merchant(int id) => _send(
    () => _dio.get<dynamic>('$_base/merchants/$id'),
    (b) => Merchant.fromJson(asMap(b)['data']),
  );

  Future<PagedResult<FoodSummary>> foods({
    String? q,
    List<String> tags = const [],
    int? merchantId,
    FoodSort sort = FoodSort.popular,
    int page = 1,
    int perPage = 20,
  }) {
    final query = q?.trim() ?? '';
    return _send(
      () => _dio.get<dynamic>(
        '$_base/foods',
        queryParameters: <String, dynamic>{
          if (query.isNotEmpty) 'q': query,
          if (tags.isNotEmpty) 'tags[]': tags,
          'merchant_id': ?merchantId,
          'sort': sort.name,
          'page': page,
          'per_page': perPage,
        },
      ),
      (b) => PagedResult.fromJson(b, FoodSummary.fromJson),
    );
  }

  Future<Food> food(int id) => _send(
    () => _dio.get<dynamic>('$_base/foods/$id'),
    (b) => Food.fromJson(asMap(b)['data']),
  );

  Future<List<Tag>> popularTags() => _send(
    () => _dio.get<dynamic>('$_base/tags/popular'),
    (b) => asMap(b).list('data', Tag.fromJson),
  );

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object? body) decode,
  ) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    try {
      return decode(response.data);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}
