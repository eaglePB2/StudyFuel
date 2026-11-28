import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/config/app_config.dart';

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => const SecureTokenStore(),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createApiClient(
    baseUrl: kApiBaseUrl,
    tokenStore: ref.watch(tokenStoreProvider),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Builds the API client. [adapter] is for tests.
Dio createApiClient({
  required String baseUrl,
  required TokenStore tokenStore,
  HttpClientAdapter? adapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Accept': 'application/json'},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  dio.interceptors.addAll([
    BearerTokenInterceptor(tokenStore),
    const ApiErrorInterceptor(),
  ]);
  return dio;
}

/// Adds `Authorization: Bearer <token>` only when a token is stored.
class BearerTokenInterceptor extends Interceptor {
  BearerTokenInterceptor(this._store);

  final TokenStore _store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _store.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Maps failures to [ApiException], stored in `DioException.error`.
class ApiErrorInterceptor extends Interceptor {
  const ApiErrorInterceptor();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err.copyWith(error: mapDioException(err)));
  }
}

ApiException mapDioException(DioException err) {
  switch (err.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const ApiNetworkException(isTimeout: true);
    case DioExceptionType.connectionError:
      return const ApiNetworkException();
    case DioExceptionType.badResponse:
      return _fromStatus(err.response);
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
    case DioExceptionType.unknown:
      return const ApiUnknownException();
  }
}

ApiException _fromStatus(Response<dynamic>? response) {
  final status = response?.statusCode ?? 0;
  final data = response?.data;
  final body = data is Map<String, dynamic> ? data : null;
  final serverMessage = body?['message'] is String
      ? body!['message'] as String
      : null;
  if (status == 401) {
    return serverMessage == null
        ? const ApiUnauthorizedException()
        : ApiUnauthorizedException(serverMessage);
  }
  if (status == 403) {
    return serverMessage == null
        ? const ApiForbiddenException()
        : ApiForbiddenException(serverMessage);
  }
  if (status == 422) {
    final fields = <String, List<String>>{};
    final errors = body?['errors'];
    if (errors is Map<String, dynamic>) {
      errors.forEach((key, value) {
        if (value is List<dynamic>) {
          fields[key] = value.map((e) => e.toString()).toList();
        } else if (value != null) {
          fields[key] = [value.toString()];
        }
      });
    }
    return ApiValidationException(
      serverMessage ?? 'Please check the highlighted fields.',
      fieldErrors: fields,
    );
  }
  if (status >= 500) return ApiServerException(status);
  return ApiUnknownException(serverMessage ?? 'Something went wrong.');
}
