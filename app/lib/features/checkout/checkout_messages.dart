import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';

/// Copy for checkout and payment failures. Mirrors BrowseMessages.
abstract final class CheckoutMessages {
  static const paymentDeclined = "Payment didn't go through. Try again.";
  static const gatewayError = "Payment isn't responding. Try again.";
  static const orderTimedOut = 'That order timed out. Starting a new one.';
  static const cartChanged =
      'Something in your cart changed. Check the details below.';
  static const outOfStock =
      'Something in your order just sold out. Check the details below.';
  static const paymentCancelled = 'Payment cancelled. Your cart is still here.';
  static const slotTaken = 'That time was just taken. Pick another time.';
  static const slotTakenNotCharged =
      'That time was just taken. You were not charged. Pick another time.';
  static const noSlots =
      'No pickup times left today. Order ASAP or come back tomorrow.';
  static const chooseTime = 'Choose a time';
  static const paymentRefunded =
      "That order couldn't be completed, so your payment was refunded in full. "
      'Go back and check out again.';
  static const amountTooSmall =
      'This order is below the minimum for card payment. Add something to '
      'your cart.';

  /// [minimumSen] is the server's `minimum_sen`.
  static String belowMinimum(int minimumSen) =>
      'The order total is below the minimum of ${SfPrice.format(minimumSen)} '
      'for card payment. Add something to your cart.';

  static const notPayable =
      "This order can't be paid any more. Go back and check out again.";

  /// Failures of quote, create-order, capture and cancel calls.
  static String messageFor(ApiException e) {
    return switch (e.code) {
      'payment_gateway_error' => gatewayError,
      'payment_declined' => paymentDeclined,
      'order_expired' => orderTimedOut,
      'order_not_payable' => notPayable,
      'payment_refunded' => paymentRefunded,
      'amount_too_small' => amountTooSmall,
      'out_of_stock' => outOfStock,
      'not_found' =>
        "We couldn't find that stall or order. It may have been "
            'removed.',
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
        ApiForbiddenException() => "Your account can't place orders.",
        ApiValidationException() =>
          "Your cart isn't valid. Remove items you don't need and try again.",
        _ => 'Something went wrong. Please try again.',
      },
    };
  }

  /// The server refused the cart itself (1-20 lines, quantities 1-20): asking
  /// again can never work, the student has to change the cart.
  static bool needsCartEdit(ApiException e) =>
      e is ApiValidationException && e.code == null;

  /// Whether repeating the same capture call is safe and useful. Capture is
  /// idempotent, so a lost connection or a gateway outage just retries.
  static bool isTransient(ApiException e) =>
      e is ApiNetworkException ||
      e is ApiServerException ||
      e is ApiThrottledException ||
      e.code == 'payment_gateway_error';

  static String blocking(QuoteBlocking b) => switch (b) {
    QuoteBlocking.merchantClosed =>
      'This stall is closed right now. You can order when it opens.',
    QuoteBlocking.merchantPaused =>
      'This stall has paused new orders. Try again soon.',
    QuoteBlocking.closingSoon =>
      'This stall is about to close and is not taking new orders. Try '
          'again when it reopens.',
    QuoteBlocking.merchantUnavailable =>
      'This stall is not available right now.',
  };

  static String problem(QuoteLine line) => switch (line.problem) {
    LineProblem.soldOut => 'Sold out',
    LineProblem.unavailable => 'No longer available',
    LineProblem.insufficientStock => 'Only ${line.stock} left',
    null => '',
  };
}
