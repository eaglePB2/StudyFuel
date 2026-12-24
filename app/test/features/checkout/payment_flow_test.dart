import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/cart/cart_state.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

const _declined = ApiValidationException('x', code: 'payment_declined');
const _expired = ApiValidationException('x', code: 'order_expired');
const _outOfStock = ApiValidationException('x', code: 'out_of_stock');
const _notPayable = ApiValidationException('x', code: 'order_not_payable');
const _gateway = ApiUnknownException('x', 'payment_gateway_error');

Future<CheckoutHarness> _pump(
  WidgetTester t,
  FakeCheckoutRepository repo, {
  DateTime Function()? now,
  String start = '/checkout',
}) => pumpCheckoutApp(t, repo, now: now, start: start);

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await settle(t);
  // Let a route transition finish.
  await t.pump(const Duration(milliseconds: 400));
}

/// Checkout -> Pay -> the (fake) PayPal page.
Future<void> _toPayPal(WidgetTester t) async {
  await _tap(t, 'Pay · RM 17.00');
  expect(find.textContaining('Fake PayPal'), findsOneWidget);
}

PaymentState _state(CheckoutHarness h) => h.container.read(paymentProvider);

void main() {
  group('happy path', () {
    testWidgets('pay -> PayPal -> approve -> capture -> success', (t) async {
      final repo = FakeCheckoutRepository();
      final h = await _pump(t, repo);
      await _tap(t, 'Pay · RM 17.00');

      expect(topPath(h.router), '/checkout/pay');
      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('Fake PayPal $approveUrl'), findsOneWidget);
      expect(repo.count('create'), 1);
      expect(h.cart.isEmpty, isFalse);

      await _tap(t, 'Approve at PayPal');
      expect(repo.count('capture:501'), 1);
      expect(h.cart.isEmpty, isTrue);
      expect(find.text('Payment successful'), findsOneWidget);
      expect(find.text('SF-7K3Q9P'), findsOneWidget);
      expect(find.textContaining('at Kopi Corner (demo)'), findsOneWidget);
      expect(find.text('Back to menu'), findsOneWidget);
    });

    testWidgets('the order code is large, selectable and tabular', (t) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      final code = t.widget<SelectableText>(find.byType(SelectableText));
      expect(code.data, 'SF-7K3Q9P');
      expect(code.style!.fontSize, greaterThanOrEqualTo(32));
      expect(
        code.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(h.cart.isEmpty, isTrue);
    });

    testWidgets('ready time shows in campus time; no ready_at, no line', (
      t,
    ) async {
      final ready = DateTime.utc(2026, 11, 30, 1, 31, 10);
      final local = TimeOfDay.fromDateTime(ready.add(const Duration(hours: 8)));
      await _pump(
        t,
        FakeCheckoutRepository(
          onCapture: (_) async => paidOrderOf(readyAt: '2026-11-30T01:31:10Z'),
        ),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      final context = t.element(find.text('Payment successful'));
      final expected = MaterialLocalizations.of(context).formatTimeOfDay(
        local,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
      expect(
        find.text('Ready around $expected at Kopi Corner (demo)'),
        findsOneWidget,
      );
    });

    testWidgets('without ready_at the line is omitted', (t) async {
      await _pump(
        t,
        FakeCheckoutRepository(
          onCapture: (_) async =>
              Order.fromJson({...paidOrderJson(), 'ready_at': null}),
        ),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(find.text('Payment successful'), findsOneWidget);
      expect(find.textContaining('Ready around'), findsNothing);
    });

    testWidgets('Back to menu goes home and resets the payment', (t) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      await _tap(t, 'Back to menu');
      expect(topPath(h.router), '/student/menu');
      expect(_state(h), isA<PaymentIdle>());
    });

    testWidgets('View order is primary, opens the order over the Orders tab', (
      t,
    ) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(find.widgetWithText(SfButton, 'View order'), findsOneWidget);
      expect(
        t.widget<SfButton>(find.widgetWithText(SfButton, 'View order')).variant,
        SfButtonVariant.filled,
      );
      expect(
        t
            .widget<SfButton>(find.widgetWithText(SfButton, 'Back to menu'))
            .variant,
        SfButtonVariant.outlined,
      );

      await _tap(t, 'View order');
      expect(topPath(h.router), '/student/orders/501');
      expect(find.text('order 501'), findsOneWidget);
      expect(_state(h), isA<PaymentIdle>());

      // Back lands on the Orders tab, not the payment.
      h.router.pop();
      await settle(t);
      expect(topPath(h.router), '/student/orders');
    });

    testWidgets('system Back on the result goes home, never back', (t) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      await t.binding.handlePopRoute();
      await settle(t);
      expect(topPath(h.router), '/student/menu');
    });

    testWidgets('the result is announced as a live region', (t) async {
      await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      final handle = t.ensureSemantics();
      final node = t.getSemantics(find.text('Payment successful'));
      expect(node, isNotNull);
      final live = find.ancestor(
        of: find.text('Payment successful'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      );
      expect(live, findsOneWidget);
      handle.dispose();
    });
  });

  group('web view interception', () {
    testWidgets('the order request carries the cart', (t) async {
      CartState? sent;
      final repo = FakeCheckoutRepository(
        onCreate: (cart) async {
          sent = cart;
          return createdOrderOf();
        },
      );
      await _pump(t, repo);
      await _toPayPal(t);
      expect(sent!.merchantId, 3);
      expect(sent!.lines.single.foodId, 41);
      expect(sent!.lines.single.qty, 2);
    });

    testWidgets('a PayPal page that is neither return nor cancel loads', (
      t,
    ) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      final notifier = h.container.read(paymentProvider.notifier);
      expect(
        notifier.allowNavigation('https://www.sandbox.paypal.com/a'),
        isTrue,
      );
      expect(_state(h), isA<PaymentAwaitingApproval>());
    });

    testWidgets('lookalike return and cancel URLs load and change nothing', (
      t,
    ) async {
      final h = await _pump(t, FakeCheckoutRepository());
      await _toPayPal(t);
      final notifier = h.container.read(paymentProvider.notifier);
      for (final url in [
        'http://10.0.2.2:8000.evil.com/payments/return?order=501',
        'http://10.0.2.2:8000/payments/return-evil?order=501',
        'http://10.0.2.2:8000/payments/cancel-evil?order=501',
        'http://10.0.2.2:9000/payments/return?order=501',
      ]) {
        expect(notifier.allowNavigation(url), isTrue, reason: url);
      }
      expect(_state(h), isA<PaymentAwaitingApproval>());
    });

    testWidgets(
      'return_url is matched exactly (extra params ok) and swallowed',
      (t) async {
        final h = await _pump(t, FakeCheckoutRepository());
        await _toPayPal(t);
        final notifier = h.container.read(paymentProvider.notifier);
        expect(
          notifier.allowNavigation('$returnUrl&token=T&PayerID=P'),
          isFalse,
        );
        await settle(t);
        expect(find.text('Payment successful'), findsOneWidget);
      },
    );

    testWidgets(
      'cancel_url is matched exactly (extra params ok) and swallowed',
      (t) async {
        final repo = FakeCheckoutRepository();
        final h = await _pump(t, repo);
        await _toPayPal(t);
        final notifier = h.container.read(paymentProvider.notifier);
        expect(notifier.allowNavigation('$cancelUrl&token=T'), isFalse);
        await settle(t);
        expect(repo.count('cancel:501'), 1);
        expect(repo.count('capture:501'), 0);
      },
    );

    testWidgets('urls are ignored when no payment is waiting', (t) async {
      final h = await _pump(t, FakeCheckoutRepository());
      expect(
        h.container.read(paymentProvider.notifier).allowNavigation(returnUrl),
        isTrue,
      );
    });

    testWidgets('a second return_url while capturing does not capture twice', (
      t,
    ) async {
      final gate = Completer<Order>();
      final repo = FakeCheckoutRepository(onCapture: (_) => gate.future);
      final h = await _pump(t, repo);
      await _toPayPal(t);
      final notifier = h.container.read(paymentProvider.notifier)
        ..allowNavigation(returnUrl)
        ..allowNavigation(returnUrl);
      await settle(t);
      expect(repo.count('capture:501'), 1);
      expect(notifier, isNotNull);
      gate.complete(paidOrderOf());
      await settle(t);
    });
  });

  group('cancel', () {
    testWidgets('cancel_url on the page: cancel, back to checkout, cart kept', (
      t,
    ) async {
      final repo = FakeCheckoutRepository();
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Cancel at PayPal');
      expect(repo.count('cancel:501'), 1);
      expect(repo.count('capture:501'), 0);
      expect(topPath(h.router), '/checkout');
      expect(h.cart.isEmpty, isFalse);
      expect(
        find.text('Payment cancelled. Your cart is still here.'),
        findsOneWidget,
      );
      expect(find.text('Pay · RM 17.00'), findsOneWidget);
    });

    testWidgets('the close button asks, then cancels (tooltip)', (t) async {
      final repo = FakeCheckoutRepository();
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await t.tap(find.byTooltip('Cancel payment'));
      await settle(t);
      expect(repo.count('cancel:501'), 0);
      await _tap(t, 'Cancel payment');
      expect(repo.count('cancel:501'), 1);
      expect(topPath(h.router), '/checkout');
    });

    testWidgets('system Back on the first PayPal page asks, then cancels', (
      t,
    ) async {
      final repo = FakeCheckoutRepository();
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await t.binding.handlePopRoute();
      await settle(t);
      expect(repo.count('cancel:501'), 0);
      await _tap(t, 'Cancel payment');
      expect(repo.count('cancel:501'), 1);
      expect(topPath(h.router), '/checkout');
    });

    testWidgets('a failing cancel still returns to checkout', (t) async {
      final repo = FakeCheckoutRepository(
        onCancel: (_) async => throw const ApiNetworkException(),
      );
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Cancel at PayPal');
      expect(topPath(h.router), '/checkout');
      expect(h.cart.isEmpty, isFalse);
    });

    testWidgets('after cancelling, Pay can be tapped again', (t) async {
      final repo = FakeCheckoutRepository();
      await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Cancel at PayPal');
      await _toPayPal(t);
      expect(repo.count('create'), 2);
    });
  });

  group('confirming payment', () {
    testWidgets('shows a non-dismissable live message while capturing', (
      t,
    ) async {
      final gate = Completer<Order>();
      final repo = FakeCheckoutRepository(onCapture: (_) => gate.future);
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(find.text('Confirming payment…'), findsOneWidget);
      expect(_state(h), isA<PaymentCapturing>());
      expect(
        find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
        findsWidgets,
      );
      final live = find.ancestor(
        of: find.text('Confirming payment…'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      );
      expect(live, findsOneWidget);

      await t.binding.handlePopRoute();
      await settle(t);
      expect(find.text('Confirming payment…'), findsOneWidget);
      expect(topPath(h.router), '/checkout/pay');

      gate.complete(paidOrderOf());
      await settle(t);
      expect(find.text('Payment successful'), findsOneWidget);
    });
  });

  group('failures', () {
    testWidgets('payment_declined: copy, cart kept, retry reopens same page', (
      t,
    ) async {
      var first = true;
      final repo = FakeCheckoutRepository(
        onCapture: (_) async {
          if (first) {
            first = false;
            throw _declined;
          }
          return paidOrderOf();
        },
      );
      final h = await _pump(t, repo, now: () => DateTime.utc(2026, 11, 30));
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text("Payment didn't go through. Try again."),
        findsOneWidget,
      );
      expect(h.cart.isEmpty, isFalse);
      await _tap(t, 'Try again');
      expect(find.text('Fake PayPal $approveUrl'), findsOneWidget);
      expect(repo.count('create'), 1);
      await _tap(t, 'Approve at PayPal');
      expect(find.text('Payment successful'), findsOneWidget);
    });

    testWidgets('payment_declined after expiry: retry makes a new order', (
      t,
    ) async {
      final repo = FakeCheckoutRepository(
        onCreate: (_) async =>
            createdOrderOf(expiresAt: '2026-11-30T09:15:00Z'),
        onCapture: (_) async => throw _declined,
      );
      await _pump(t, repo, now: () => DateTime.utc(2026, 11, 30, 10));
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      repo.onCapture = (_) async => paidOrderOf();
      await _tap(t, 'Try again');
      expect(repo.count('create'), 2);
      expect(find.text('Fake PayPal $approveUrl'), findsOneWidget);
    });

    testWidgets('order_expired: starts a new order with brief copy', (t) async {
      final gate = Completer<CreatedOrder>();
      var captures = 0;
      var creates = 0;
      final repo = FakeCheckoutRepository(
        onCreate: (_) {
          creates++;
          return creates == 1 ? Future.value(createdOrderOf()) : gate.future;
        },
        onCapture: (_) async {
          captures++;
          if (captures == 1) throw _expired;
          return paidOrderOf();
        },
      );
      await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text('That order timed out. Starting a new one.'),
        findsOneWidget,
      );
      gate.complete(createdOrderOf());
      await settle(t);
      expect(repo.count('create'), 2);
      expect(find.textContaining('Fake PayPal'), findsOneWidget);
      await _tap(t, 'Approve at PayPal');
      expect(find.text('Payment successful'), findsOneWidget);
    });

    testWidgets('out_of_stock: back to checkout, refreshed quote, explained', (
      t,
    ) async {
      var quotes = 0;
      final repo = FakeCheckoutRepository(
        onQuote: (_) async {
          quotes++;
          return quotes == 1
              ? quoteOf()
              : quoteOf(
                  lines: [quoteLineJson(problem: 'sold_out', stock: 0)],
                  total: 0,
                );
        },
        onCapture: (_) async => throw _outOfStock,
      );
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(topPath(h.router), '/checkout');
      expect(repo.count('quote'), 2);
      expect(
        find.text(
          'Something in your order just sold out. Check the details below.',
        ),
        findsOneWidget,
      );
      expect(find.text('Sold out'), findsOneWidget);
      expect(h.cart.isEmpty, isFalse);
    });

    testWidgets('payment_gateway_error: retry captures again, no new order', (
      t,
    ) async {
      var captures = 0;
      final repo = FakeCheckoutRepository(
        onCapture: (_) async {
          captures++;
          if (captures == 1) throw _gateway;
          return paidOrderOf();
        },
      );
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(find.text("Payment isn't responding. Try again."), findsOneWidget);
      expect(h.cart.isEmpty, isFalse);
      await _tap(t, 'Try again');
      expect(repo.count('capture:501'), 2);
      expect(repo.count('create'), 1);
      expect(find.text('Payment successful'), findsOneWidget);
    });

    testWidgets('a network error while capturing is retryable', (t) async {
      var captures = 0;
      final repo = FakeCheckoutRepository(
        onCapture: (_) async {
          captures++;
          if (captures == 1) throw const ApiNetworkException();
          return paidOrderOf();
        },
      );
      await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      await _tap(t, 'Try again');
      expect(find.text('Payment successful'), findsOneWidget);
    });

    testWidgets('order_not_payable: no retry, Back to checkout', (t) async {
      final h = await _pump(
        t,
        FakeCheckoutRepository(onCapture: (_) async => throw _notPayable),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text(
          "This order can't be paid any more. Go back and check out again.",
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
      await _tap(t, 'Back to checkout');
      expect(topPath(h.router), '/checkout');
      expect(find.text('Pay · RM 17.00'), findsOneWidget);
    });

    // SF-P4-CHKO-138
    testWidgets('payment_refunded: says refunded, no retry of the dead order', (
      t,
    ) async {
      const refunded = ApiValidationException('x', code: 'payment_refunded');
      final repo = FakeCheckoutRepository(
        onCapture: (_) async => throw refunded,
      );
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text(
          "That order couldn't be completed, so your payment was refunded in "
          'full. Go back and check out again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
      expect(repo.count('capture:501'), 1);
      expect(repo.count('create'), 1);
      await _tap(t, 'Back to checkout');
      expect(topPath(h.router), '/checkout');
      expect(h.cart.isEmpty, isFalse);
    });

    testWidgets('forbidden: copy, no retry', (t) async {
      await _pump(
        t,
        FakeCheckoutRepository(
          onCapture: (_) async =>
              throw const ApiForbiddenException('x', 'forbidden'),
        ),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(find.text("Your account can't place orders."), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('404 not_found: copy, no retry', (t) async {
      await _pump(
        t,
        FakeCheckoutRepository(
          onCapture: (_) async =>
              throw const ApiUnknownException('x', 'not_found'),
        ),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.textContaining("couldn't find that stall or order"),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('system Back on a failure goes back to checkout', (t) async {
      final h = await _pump(
        t,
        FakeCheckoutRepository(onCapture: (_) async => throw _notPayable),
      );
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      await t.binding.handlePopRoute();
      await settle(t);
      expect(topPath(h.router), '/checkout');
    });
  });

  group('creating the order', () {
    testWidgets('cart_invalid: stays on checkout with the returned quote', (
      t,
    ) async {
      final repo = FakeCheckoutRepository(
        onCreate: (_) async => throw CartInvalidException(
          quoteOf(
            lines: [quoteLineJson(problem: 'sold_out', stock: 0)],
            total: 0,
          ),
        ),
      );
      final h = await _pump(t, repo);
      await _tap(t, 'Pay · RM 17.00');
      expect(topPath(h.router), '/checkout');
      expect(
        find.text('Something in your cart changed. Check the details below.'),
        findsOneWidget,
      );
      expect(find.text('Sold out'), findsOneWidget);
      expect(find.text('Pay · RM 0.00'), findsOneWidget);
      expect(repo.count('quote'), 1);
    });

    testWidgets('a gateway error shows a notice on checkout', (t) async {
      final h = await _pump(
        t,
        FakeCheckoutRepository(onCreate: (_) async => throw _gateway),
      );
      await _tap(t, 'Pay · RM 17.00');
      expect(topPath(h.router), '/checkout');
      expect(find.text("Payment isn't responding. Try again."), findsOneWidget);
      expect(_state(h), isA<PaymentIdle>());
    });

    // SF-P4-CHKO-138
    testWidgets(
      'amount_too_small: minimum from the server, Pay off, cart link',
      (t) async {
        final repo = FakeCheckoutRepository(
          onQuote: (_) async => quoteOf(total: 150),
          onCreate: (_) async => throw const AmountTooSmallException(200),
        );
        final h = await _pump(t, repo);
        await _tap(t, 'Pay · RM 1.50');
        const message =
            'The order total is below the minimum of RM 2.00 for card payment. '
            'Add something to your cart.';
        expect(find.text(message), findsOneWidget);
        expect(topPath(h.router), '/checkout');
        expect(find.text('Try again'), findsNothing);
        expect(repo.count('create'), 1);
        // Pay is off: repeating the same call can only fail again.
        final pay = t.widget<SfButton>(
          find.widgetWithText(SfButton, 'Pay · RM 1.50'),
        );
        expect(pay.onPressed, isNull);
        await _tap(t, 'Back to cart');
        expect(topPath(h.router), '/student/cart');
        expect(repo.count('create'), 1);
      },
    );

    // SF-P4-CHKO-138
    testWidgets(
      'amount_too_small: the warning clears once the total reaches it',
      (t) async {
        var total = 150;
        final repo = FakeCheckoutRepository(
          onQuote: (_) async => quoteOf(total: total),
          onCreate: (_) async => throw const AmountTooSmallException(200),
        );
        final h = await _pump(t, repo);
        await _tap(t, 'Pay · RM 1.50');
        expect(
          find.textContaining('below the minimum of RM 2.00'),
          findsOneWidget,
        );
        total = 250;
        await h.container.read(checkoutQuoteProvider.notifier).refresh();
        await settle(t);
        expect(find.textContaining('below the minimum'), findsNothing);
        expect(find.text('Back to cart'), findsNothing);
        final pay = t.widget<SfButton>(
          find.widgetWithText(SfButton, 'Pay · RM 2.50'),
        );
        expect(pay.onPressed, isNotNull);
      },
    );

    testWidgets('offline shows a notice and Pay stays usable', (t) async {
      var fail = true;
      final repo = FakeCheckoutRepository(
        onCreate: (_) async =>
            fail ? throw const ApiNetworkException() : createdOrderOf(),
      );
      await _pump(t, repo);
      await _tap(t, 'Pay · RM 17.00');
      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      fail = false;
      await _toPayPal(t);
    });

    testWidgets('Pay shows a spinner and ignores taps while creating', (
      t,
    ) async {
      final gate = Completer<CreatedOrder>();
      final repo = FakeCheckoutRepository(onCreate: (_) => gate.future);
      await _pump(t, repo);
      await t.tap(find.text('Pay · RM 17.00'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.tap(find.text('Pay · RM 17.00'), warnIfMissed: false);
      await t.pump();
      expect(repo.count('create'), 1);
      gate.complete(createdOrderOf());
      await settle(t);
      expect(find.textContaining('Fake PayPal'), findsOneWidget);
    });

    testWidgets('Back while creating: order released, Pay works again', (
      t,
    ) async {
      final gate = Completer<CreatedOrder>();
      final repo = FakeCheckoutRepository(onCreate: (_) => gate.future);
      final h = await _pump(t, repo, start: '/student/cart');
      unawaited(h.router.push('/checkout'));
      await settle(t);
      await t.tap(find.text('Pay · RM 17.00'));
      await t.pump();
      expect(_state(h), isA<PaymentCreating>());

      h.router.pop();
      await settle(t);
      await t.pump(const Duration(milliseconds: 400));
      gate.complete(createdOrderOf());
      await settle(t);

      expect(_state(h), isA<PaymentIdle>());
      expect(repo.count('cancel:501'), 1);
      expect(topPath(h.router), '/student/cart');

      repo.onCreate = (_) async => createdOrderOf();
      unawaited(h.router.push('/checkout'));
      await settle(t);
      await _toPayPal(t);
      expect(repo.count('create'), 2);
    });

    testWidgets('a non-API error while capturing shows a retry', (t) async {
      var captures = 0;
      final repo = FakeCheckoutRepository(
        onCapture: (_) async {
          captures++;
          if (captures == 1) throw StateError('boom');
          return paidOrderOf();
        },
      );
      await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Approve at PayPal');
      expect(
        find.text(
          'Something went wrong on our side. Please try again shortly.',
        ),
        findsOneWidget,
      );
      await _tap(t, 'Try again');
      expect(find.text('Payment successful'), findsOneWidget);
    });

    testWidgets('a non-API error while creating shows a notice', (t) async {
      final repo = FakeCheckoutRepository(
        onCreate: (_) async => throw StateError('boom'),
      );
      final h = await _pump(t, repo);
      await _tap(t, 'Pay · RM 17.00');
      expect(_state(h), isA<PaymentIdle>());
      expect(find.textContaining('Something went wrong'), findsOneWidget);
    });

    testWidgets('a non-API error while cancelling still returns to checkout', (
      t,
    ) async {
      final repo = FakeCheckoutRepository(
        onCancel: (_) async => throw StateError('boom'),
      );
      final h = await _pump(t, repo);
      await _toPayPal(t);
      await _tap(t, 'Cancel at PayPal');
      expect(_state(h), isA<PaymentIdle>());
      expect(topPath(h.router), '/checkout');
    });
  });
}
