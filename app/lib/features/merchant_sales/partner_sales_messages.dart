import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for stall-side sales failures. Mirrors PartnerStoreMessages.
abstract final class PartnerSalesMessages {
  static const exportThrottled = 'Too many exports. Try again in a minute.';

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
    ApiForbiddenException() => 'Only stall accounts can see sales.',
    _ => 'Something went wrong. Please try again.',
  };

  /// The snackbar text of a failed export.
  static String exportFailed(ApiException e) =>
      e is ApiThrottledException ? exportThrottled : messageFor(e);
}
