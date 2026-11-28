import 'package:studyfuel/core/api/api_exception.dart';

/// The one place that turns an [ApiException] into copy for the user.
/// The server `message` is used only for codes this app does not know.
abstract final class AuthMessages {
  static String messageFor(ApiException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Your session has ended. Please sign in again.';
      case 'account_deactivated':
        return 'This account has been deactivated. Contact support if you '
            'think this is a mistake.';
      case 'email_unverified':
        return 'Please verify your email first.';
      case 'invalid_credentials':
        return 'Wrong email or password. Please try again.';
      case 'invalid_code':
        return 'That code is not right. Check it and try again.';
      case 'code_expired':
        return 'That code has expired. Request a new one.';
      case 'too_many_attempts':
        return 'Too many wrong codes. Request a new code and try again.';
      case 'throttled':
        return _throttled(e.retryAfter);
    }
    if (e.code != null) return e.message;
    return switch (e) {
      ApiNetworkException(isTimeout: true) =>
        'The server took too long to respond. Check your connection and '
            'try again.',
      ApiNetworkException() =>
        'Could not reach the server. Check your connection and try again.',
      ApiServerException() =>
        'Something went wrong on our side. Please try again shortly.',
      ApiUnauthorizedException() =>
        'Your session has ended. Please sign in again.',
      ApiThrottledException() => _throttled(e.retryAfter),
      _ => e.message,
    };
  }

  static String _throttled(int? seconds) {
    if (seconds == null || seconds <= 0) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    final unit = seconds == 1 ? 'second' : 'seconds';
    return 'Too many attempts. Please wait $seconds $unit and try again.';
  }
}

/// Shorthand for [AuthMessages.messageFor].
String messageFor(ApiException e) => AuthMessages.messageFor(e);
