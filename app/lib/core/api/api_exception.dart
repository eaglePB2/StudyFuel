import 'package:dio/dio.dart';

/// Typed API failure. The error interceptor puts one of these in
/// `DioException.error`.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.code, this.retryAfter});

  final String message;

  /// Machine-readable `code` from the response body, if any (e.g.
  /// `invalid_credentials`, `email_unverified`, `throttled`).
  final String? code;

  /// Seconds to wait before retrying (`retry_after`, 429 responses).
  final int? retryAfter;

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
  const ApiUnauthorizedException([
    super.message = 'Please sign in again.',
    String? code,
  ]) : super(code: code);
}

/// 403: signed in but not allowed.
final class ApiForbiddenException extends ApiException {
  const ApiForbiddenException([
    super.message = 'You are not allowed to do that.',
    String? code,
  ]) : super(code: code);
}

/// 422: field errors keyed by field name, or only a [code] (e.g.
/// `invalid_credentials`, `invalid_code`) with no field errors.
final class ApiValidationException extends ApiException {
  const ApiValidationException(
    super.message, {
    this.fieldErrors = const <String, List<String>>{},
    super.code,
  });

  final Map<String, List<String>> fieldErrors;
}

/// 429: rate limit hit. [retryAfter] is in seconds when the server sent it.
final class ApiThrottledException extends ApiException {
  const ApiThrottledException([
    super.message = 'Too many attempts. Try again shortly.',
    int? retryAfter,
    String? code = 'throttled',
  ]) : super(code: code, retryAfter: retryAfter);
}

/// 5xx.
final class ApiServerException extends ApiException {
  const ApiServerException(this.statusCode)
    : super('The server had a problem. Try again shortly.');

  final int statusCode;
}

/// Anything else (other 4xx, parse errors, cancelled requests).
final class ApiUnknownException extends ApiException {
  const ApiUnknownException([
    super.message = 'Something went wrong.',
    String? code,
  ]) : super(code: code);
}
