import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/api/token_store.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => const SecureTokenStore(),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createApiClient(
    baseUrl: kApiBaseUrl,
    tokenStore: ref.watch(tokenStoreProvider),
    // Read lazily: a 401 or deactivated account on an authenticated call
    // ends the session.
    onUnauthorized: (e) =>
        ref.read(sessionProvider.notifier).handleUnauthorized(e),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Builds the API client. [adapter] is for tests.
Dio createApiClient({
  required String baseUrl,
  required TokenStore tokenStore,
  HttpClientAdapter? adapter,
  void Function(ApiException error)? onUnauthorized,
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
    if (onUnauthorized != null) UnauthorizedInterceptor(onUnauthorized),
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

/// Calls [onUnauthorized] when a request that carried a bearer token gets a
/// 401 or a 403 `account_deactivated`, so a revoked, expired or deactivated
/// token signs the user out.
class UnauthorizedInterceptor extends Interceptor {
  const UnauthorizedInterceptor(this.onUnauthorized);

  final void Function(ApiException error) onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final error = err.error;
    if (error is ApiException &&
        endsSession(error) &&
        err.requestOptions.headers.containsKey('Authorization')) {
      onUnauthorized(error);
    }
    handler.next(err);
  }
}

/// Errors that end the session: a 401, or a deactivated account.
bool endsSession(ApiException e) =>
    e is ApiUnauthorizedException || e.code == 'account_deactivated';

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
  final code = body?['code'] is String ? body!['code'] as String : null;
  final retryAfter = _asInt(body?['retry_after']);
  if (status == 401) {
    return serverMessage == null
        ? ApiUnauthorizedException('Please sign in again.', code)
        : ApiUnauthorizedException(serverMessage, code);
  }
  if (status == 403) {
    return serverMessage == null
        ? ApiForbiddenException('You are not allowed to do that.', code)
        : ApiForbiddenException(serverMessage, code);
  }
  if (status == 429) {
    return ApiThrottledException(
      serverMessage ?? 'Too many attempts. Try again shortly.',
      retryAfter ?? _asInt(response?.headers.value('retry-after')),
      code ?? 'throttled',
    );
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
      code: code,
    );
  }
  if (status >= 500) return ApiServerException(status);
  return ApiUnknownException(serverMessage ?? 'Something went wrong.', code);
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.ceil();
  if (value is String) return int.tryParse(value);
  return null;
}
