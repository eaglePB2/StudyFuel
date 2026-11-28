import 'package:dio/dio.dart';

/// Typed API failure. The error interceptor puts one of these in
/// `DioException.error`.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  /// The mapped exception of a failed Dio call, or [ApiUnknownException].
  static ApiException of(Object error) {
    if (error is ApiException) return error;
    if (error is DioException && error.error is ApiException) {
      return error.error! as ApiException;
    }
    return ApiUnknownException(error.toString());
  }

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure or timeout.
final class ApiNetworkException extends ApiException {
  const ApiNetworkException({this.isTimeout = false})
    : super('Could not reach the server.');

  final bool isTimeout;
}

/// 401: missing, expired or invalid token.
final class ApiUnauthorizedException extends ApiException {
  const ApiUnauthorizedException([super.message = 'Please sign in again.']);
}

/// 403: signed in but not allowed.
final class ApiForbiddenException extends ApiException {
  const ApiForbiddenException([
    super.message = 'You are not allowed to do that.',
  ]);
}

/// 422: field errors, keyed by field name.
final class ApiValidationException extends ApiException {
  const ApiValidationException(
    super.message, {
    this.fieldErrors = const <String, List<String>>{},
  });

  final Map<String, List<String>> fieldErrors;
}

/// 5xx.
final class ApiServerException extends ApiException {
  const ApiServerException(this.statusCode)
    : super('The server had a problem. Try again shortly.');

  final int statusCode;
}

/// Anything else (other 4xx, parse errors, cancelled requests).
final class ApiUnknownException extends ApiException {
  const ApiUnknownException([super.message = 'Something went wrong.']);
}
