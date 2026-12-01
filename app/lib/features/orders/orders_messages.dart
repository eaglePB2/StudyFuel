import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for orders, rating and review failures. Mirrors CheckoutMessages.
abstract final class OrdersMessages {
  static String messageFor(ApiException e) {
    return switch (e.code) {
      'order_not_collected' => 'You can rate items once the order is collected.',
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
        ApiForbiddenException() => 'Only students can view or rate orders.',
        ApiValidationException() =>
          'Pick 1 to 5 stars and keep your comment under 500 characters.',
        _ => 'Something went wrong. Please try again.',
      },
    };
  }
}
