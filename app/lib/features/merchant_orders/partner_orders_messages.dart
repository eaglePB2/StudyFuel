import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for stall-side order failures. Mirrors OrdersMessages.
abstract final class PartnerOrdersMessages {
  static const handoverNotFound = 'No order with that code at your stall';
  static const orderMovedOn = 'Order already moved on';

  static String messageFor(ApiException e) {
    return switch (e.code) {
      'invalid_transition' => orderMovedOn,
      'not_found' => "We couldn't find that order. It may have been removed.",
      _ => switch (e) {
        ApiNetworkException(isTimeout: true) =>
          'The server took too long to respond. Check your connection and '
              'try again.',
        ApiNetworkException() =>
          'Could not reach the server. Check your connection and try again.',
        ApiThrottledException() =>
          'Too many attempts. Please wait a moment and try again.',
        ApiServerException() =>
          'Something went wrong on our side. Please try again shortly.',
        ApiUnauthorizedException() =>
          'Your session has ended. Please sign in again.',
        ApiForbiddenException() => 'Only stall accounts can manage orders.',
        ApiValidationException() =>
          'That code is not valid. Check it and try again.',
        _ => 'Something went wrong. Please try again.',
      },
    };
  }
}
