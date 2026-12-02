import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';

final partnerMenuRepositoryProvider = Provider<PartnerMenuRepository>(
  (ref) => PartnerMenuRepository(ref.watch(dioProvider)),
);

/// The endpoints of docs/api/partner-menu-v1.md. Failures are thrown as
/// [ApiException]. Request bodies are plain maps: `price_sen` and `stock`
/// must be ints, never doubles.
class PartnerMenuRepository {
  const PartnerMenuRepository(this._dio);

  static const _base = '/v1/partner';

  final Dio _dio;

  Future<PartnerMenu> list({
    MenuFilter filter = MenuFilter.all,
    String q = '',
  }) => _send(
    () => _dio.get<dynamic>(
      '$_base/foods',
      queryParameters: <String, dynamic>{
        'filter': filter.param,
        if (q.isNotEmpty) 'q': q,
      },
    ),
    PartnerMenu.fromJson,
  );

  Future<PartnerFood> get(int id) =>
      _send(() => _dio.get<dynamic>('$_base/foods/$id'), _food);

  Future<PartnerFood> create(Map<String, dynamic> body) =>
      _send(() => _dio.post<dynamic>('$_base/foods', data: body), _food);

  /// [patch] holds any subset of the create fields.
  Future<PartnerFood> update(int id, Map<String, dynamic> patch) =>
      _send(() => _dio.patch<dynamic>('$_base/foods/$id', data: patch), _food);

  Future<void> delete(int id) =>
      _send(() => _dio.delete<dynamic>('$_base/foods/$id'), (_) {});

  Future<PartnerFood> uploadImage(
    int id, {
    required String path,
    required String filename,
  }) => _send(
    () async => _dio.post<dynamic>(
      '$_base/foods/$id/image',
      data: FormData.fromMap({
        'image': await MultipartFile.fromFile(path, filename: filename),
      }),
    ),
    _food,
  );

  Future<PartnerFood> removeImage(int id) =>
      _send(() => _dio.delete<dynamic>('$_base/foods/$id/image'), _food);

  Future<List<PartnerTag>> tags(String q) => _send(
    () => _dio.get<dynamic>(
      '$_base/tags',
      queryParameters: <String, dynamic>{if (q.isNotEmpty) 'q': q},
    ),
    (b) => asMap(b).list<PartnerTag>('data', PartnerTag.fromJson),
  );

  static PartnerFood _food(Object? body) =>
      PartnerFood.fromJson(asMap(body)['data']);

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
