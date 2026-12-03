import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';

final partnerStoreRepositoryProvider = Provider<PartnerStoreRepository>(
  (ref) => PartnerStoreRepository(ref.watch(dioProvider)),
);

/// The endpoints of docs/api/partner-store-v1.md. Every call answers with the
/// full Store. Failures are thrown as [ApiException].
class PartnerStoreRepository {
  const PartnerStoreRepository(this._dio);

  static const _base = '/v1/partner/store';

  final Dio _dio;

  Future<PartnerStore> get() => _send(() => _dio.get<dynamic>(_base));

  /// [patch] holds any subset of name, description, address, phone, email.
  Future<PartnerStore> update(Map<String, dynamic> patch) =>
      _send(() => _dio.patch<dynamic>(_base, data: patch));

  /// Replaces the whole week; days not listed are closed.
  Future<PartnerStore> setHours(List<Map<String, dynamic>> hours) =>
      _send(() => _dio.put<dynamic>('$_base/hours', data: {'hours': hours}));

  Future<PartnerStore> uploadImage({
    required String path,
    required String filename,
  }) => _send(
    () async => _dio.post<dynamic>(
      '$_base/image',
      data: FormData.fromMap({
        'image': await MultipartFile.fromFile(path, filename: filename),
      }),
    ),
  );

  Future<PartnerStore> removeImage() =>
      _send(() => _dio.delete<dynamic>('$_base/image'));

  /// [minutes] 15, 30 or 60; null pauses until the stall reopens.
  Future<PartnerStore> pause(int? minutes) => _send(
    () => _dio.post<dynamic>('$_base/pause', data: {'minutes': minutes}),
  );

  Future<PartnerStore> resume() =>
      _send(() => _dio.delete<dynamic>('$_base/pause'));

  Future<PartnerStore> _send(Future<Response<dynamic>> Function() call) async {
    final Response<dynamic> response;
    try {
      response = await call();
    } on Object catch (e) {
      throw ApiException.of(e);
    }
    try {
      return PartnerStore.fromJson(asMap(response.data)['data']);
    } on Object {
      throw const ApiUnknownException(
        'Unexpected response from the server. Please try again.',
      );
    }
  }
}
