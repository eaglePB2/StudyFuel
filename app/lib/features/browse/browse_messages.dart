import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for browse failures. Mirrors AuthMessages.
abstract final class BrowseMessages {
  static String messageFor(ApiException e) {
    if (e.code == 'email_unverified') {
      return 'Please verify your email to browse the menu.';
    }
    if (e.code == 'not_found') {
      return 'We could not find that. It may have been removed.';
    }
    return switch (e) {
      ApiNetworkException(isTimeout: true) =>
        'The server took too long to respond. Check your connection and '
            'try again.',
      ApiNetworkException() =>
        'Could not reach the server. Check your connection and try again.',
      ApiThrottledException() =>
        'Too many requests. Please wait a moment and try again.',
      ApiServerException() =>
        'Something went wrong on our side. Please try again shortly.',
      ApiUnauthorizedException() =>
        'Your session has ended. Please sign in again.',
      ApiForbiddenException() => 'You are not allowed to view this.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  /// A 404 from a detail endpoint. The client maps it to an
  /// [ApiUnknownException] carrying the server's `not_found` code.
  static bool isNotFound(Object error) =>
      error is ApiException && error.code == 'not_found';
}

/// Shorthand for [BrowseMessages.isNotFound].
bool isNotFound(Object error) => BrowseMessages.isNotFound(error);
