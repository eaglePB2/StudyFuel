import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for stall-side store failures. Mirrors PartnerMenuMessages.
abstract final class PartnerStoreMessages {
  static String hiddenBanner(String reason) => reason.isEmpty
      ? 'Your stall is hidden by an admin'
      : 'Your stall is hidden by an admin: $reason';

  static String messageFor(ApiException e) => switch (e) {
    ApiNetworkException(isTimeout: true) =>
      'The server took too long to respond. Check your connection and try '
          'again.',
    ApiNetworkException() =>
      'Could not reach the server. Check your connection and try again.',
    ApiThrottledException() =>
      'Too many attempts. Please wait a moment and try again.',
    ApiServerException() =>
      'Something went wrong on our side. Please try again shortly.',
    ApiUnauthorizedException() =>
      'Your session has ended. Please sign in again.',
    ApiForbiddenException() => 'Only stall accounts can manage the store.',
    ApiValidationException() =>
      'Some details are not valid. Check them and try again.',
    _ => 'Something went wrong. Please try again.',
  };
}
