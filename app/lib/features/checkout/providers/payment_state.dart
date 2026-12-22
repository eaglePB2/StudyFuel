import 'package:studyfuel/core/components/sf_banner_variant.dart';
import 'package:studyfuel/features/checkout/data/order.dart';

/// A message the checkout screen shows after a payment attempt ended.
class PaymentNotice {
  const PaymentNotice(
    this.message,
    this.variant, {
    this.inPickup = false,
    this.minimumSen,
  });

  final String message;
  final SfBannerVariant variant;

  /// Shown in the Pickup section instead of at the top of the page.
  final bool inPickup;

  /// Set when the total was below the gateway minimum: paying again cannot
  /// work until the total reaches this many sen.
  final int? minimumSen;
}

/// What the student can do after a failure.
enum PaymentRetry {
  /// Ask the server to collect again (capture is idempotent).
  capture,

  /// Open the same payment page again, or a new order if it expired.
  approve,

  /// Create a new order.
  newOrder,

  /// Nothing to repeat; go back to checkout.
  none,
}

/// The payment flow, one state at a time (see PaymentNotifier).
sealed class PaymentState {
  const PaymentState();
}

/// Nothing in flight. [notice] says how the last attempt ended.
final class PaymentIdle extends PaymentState {
  const PaymentIdle({this.notice});

  final PaymentNotice? notice;
}

/// `POST /orders` running; [message] explains a silent retry.
final class PaymentCreating extends PaymentState {
  const PaymentCreating({this.message});

  final String? message;
}

/// The payment page is open.
final class PaymentAwaitingApproval extends PaymentState {
  const PaymentAwaitingApproval(this.created);

  final CreatedOrder created;
}

/// Approved; the server is collecting the money. Not dismissable.
final class PaymentCapturing extends PaymentState {
  const PaymentCapturing(this.created);

  final CreatedOrder created;
}

final class PaymentCancelling extends PaymentState {
  const PaymentCancelling();
}

final class PaymentFailed extends PaymentState {
  const PaymentFailed({
    required this.message,
    required this.retry,
    this.created,
  });

  final String message;
  final PaymentRetry retry;

  /// The order the failure belongs to, when there is one.
  final CreatedOrder? created;
}

final class PaymentSucceeded extends PaymentState {
  const PaymentSucceeded(this.order);

  final Order order;
}
