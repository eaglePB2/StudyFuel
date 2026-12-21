import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/sf_banner_variant.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/checkout/checkout_messages.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';
import 'package:studyfuel/features/checkout/providers/payment_url.dart';
import 'package:studyfuel/features/checkout/providers/pickup_choice_notifier.dart';

/// "Now", replaceable in tests (an order expires 15 minutes after creation).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final paymentProvider = NotifierProvider<PaymentNotifier, PaymentState>(
  PaymentNotifier.new,
);

/// The whole payment flow as one state machine:
///
/// Idle -> Creating -> AwaitingApproval -> Capturing -> Succeeded
///
/// with Cancelling (back to Idle) and Failed (retry or back to Idle) on the
/// side. Widgets only render the state and call these methods.
class PaymentNotifier extends Notifier<PaymentState> {
  @override
  PaymentState build() {
    // A different user (or none) never inherits another user's payment.
    ref.watch(cartOwnerProvider);
    return const PaymentIdle();
  }

  CheckoutRepository get _repo => ref.read(checkoutRepositoryProvider);

  /// Pay tapped on the checkout screen. A failure stays on that screen as a
  /// notice; success leaves the state at [PaymentAwaitingApproval].
  Future<void> start() async {
    if (state is! PaymentIdle) return;
    await _createOrder();
    if (state case PaymentFailed(:final message)) {
      state = PaymentIdle(
        notice: PaymentNotice(message, SfBannerVariant.error),
      );
    }
  }

  /// Decides on a web-view navigation to [url]; true lets it load. A URL
  /// matching the server's return_url (see [urlMatches]) means approved,
  /// cancel_url means the student backed out. Both are swallowed, never loaded.
  bool allowNavigation(String url) {
    final s = state;
    if (s is! PaymentAwaitingApproval) return true;
    if (urlMatches(url, s.created.payment.returnUrl)) {
      unawaited(_capture(s.created));
      return false;
    }
    if (urlMatches(url, s.created.payment.cancelUrl)) {
      unawaited(cancel());
      return false;
    }
    return true;
  }

  /// The student closed the payment page or tapped Cancel there.
  Future<void> cancel() async {
    final s = state;
    if (s is! PaymentAwaitingApproval) return;
    state = const PaymentCancelling();
    try {
      await _repo.cancel(s.created.order.id);
    } on Object {
      // Best effort: the server expires the order by itself.
    }
    state = const PaymentIdle(
      notice: PaymentNotice(
        CheckoutMessages.paymentCancelled,
        SfBannerVariant.info,
      ),
    );
  }

  /// The retry button of a [PaymentFailed].
  Future<void> retry() {
    final s = state;
    if (s is! PaymentFailed) return Future.value();
    final created = s.created;
    return switch (s.retry) {
      PaymentRetry.capture when created != null => _capture(created),
      PaymentRetry.approve when created != null => _reopen(created),
      PaymentRetry.newOrder => _createOrder(),
      _ => Future.value(),
    };
  }

  /// Leaves a failure or a finished payment.
  void reset() => state = const PaymentIdle();

  Future<void> _createOrder({String? message}) async {
    state = PaymentCreating(message: message);
    try {
      state = PaymentAwaitingApproval(
        await _repo.createOrder(
          ref.read(cartProvider),
          pickupAt: ref.read(pickupChoiceProvider).pickupAt,
        ),
      );
    } on AmountTooSmallException catch (e) {
      state = PaymentIdle(
        notice: PaymentNotice(
          CheckoutMessages.belowMinimum(e.minimumSen),
          SfBannerVariant.error,
          minimumSen: e.minimumSen,
        ),
      );
    } on SlotUnavailableException catch (e) {
      _slotTaken(CheckoutMessages.slotTaken, e.quote);
    } on CartInvalidException catch (e) {
      ref.read(checkoutQuoteProvider.notifier).replace(e.quote);
      state = const PaymentIdle(
        notice: PaymentNotice(
          CheckoutMessages.cartChanged,
          SfBannerVariant.error,
        ),
      );
    } on Object catch (e) {
      state = PaymentFailed(
        message: CheckoutMessages.messageFor(_asApi(e)),
        retry: PaymentRetry.newOrder,
      );
    }
  }

  /// Back to checkout with a banner in Pickup and a fresh grid.
  void _slotTaken(String message, Quote? quote) {
    final quoteNotifier = ref.read(checkoutQuoteProvider.notifier);
    if (quote == null) {
      unawaited(quoteNotifier.refresh());
    } else {
      quoteNotifier.replace(quote);
    }
    state = PaymentIdle(
      notice: PaymentNotice(message, SfBannerVariant.error, inPickup: true),
    );
  }

  /// A failure that is not an [ApiException] (a bug, a parse error) shows the
  /// generic "something went wrong on our side" copy with a retry, never a
  /// frozen screen.
  ApiException _asApi(Object e) =>
      e is ApiException ? e : const ApiServerException(500);

  Future<void> _reopen(CreatedOrder created) {
    if (created.order.expiresAt.isAfter(ref.read(clockProvider)())) {
      state = PaymentAwaitingApproval(created);
      return Future.value();
    }
    return _createOrder(message: CheckoutMessages.orderTimedOut);
  }

  Future<void> _capture(CreatedOrder created) async {
    state = PaymentCapturing(created);
    try {
      final order = await _repo.capture(created.order.id);
      ref.read(cartProvider.notifier).clear();
      state = PaymentSucceeded(order);
    } on SlotUnavailableException {
      // The server failed the order without charging; its cart is still here.
      _slotTaken(CheckoutMessages.slotTakenNotCharged, null);
    } on Object catch (e) {
      await _captureFailed(_asApi(e), created);
    }
  }

  Future<void> _captureFailed(ApiException e, CreatedOrder created) async {
    switch (e.code) {
      case 'order_expired':
        return _createOrder(message: CheckoutMessages.orderTimedOut);
      case 'out_of_stock':
        unawaited(ref.read(checkoutQuoteProvider.notifier).refresh());
        state = const PaymentIdle(
          notice: PaymentNotice(
            CheckoutMessages.outOfStock,
            SfBannerVariant.error,
          ),
        );
      case 'payment_declined':
        state = PaymentFailed(
          message: CheckoutMessages.paymentDeclined,
          retry: PaymentRetry.approve,
          created: created,
        );
      default:
        state = PaymentFailed(
          message: CheckoutMessages.messageFor(e),
          retry: CheckoutMessages.isTransient(e)
              ? PaymentRetry.capture
              : PaymentRetry.none,
          created: created,
        );
    }
  }
}
