import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_client.dart';

enum HealthStatus { ok, down }

class HealthRepository {
  const HealthRepository(this._dio);

  final Dio _dio;

  static const _timeout = Duration(seconds: 3);

  /// `GET /health`. Never throws: any failure means [HealthStatus.down].
  Future<HealthStatus> check() async {
    try {
      final response = await _dio.get<dynamic>(
        '/health',
        options: Options(sendTimeout: _timeout, receiveTimeout: _timeout),
      );
      final code = response.statusCode ?? 0;
      return code >= 200 && code < 300 ? HealthStatus.ok : HealthStatus.down;
    } on Object {
      return HealthStatus.down;
    }
  }
}

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(dioProvider)),
);

/// Backend health for the dev picker. `ref.invalidate` to refresh.
final healthProvider = FutureProvider.autoDispose<HealthStatus>(
  (ref) => ref.watch(healthRepositoryProvider).check(),
);
