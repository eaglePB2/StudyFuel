import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/checkout/providers/payment_state.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

Future<CheckoutHarness> _onPayPal(
  WidgetTester t,
  FakeCheckoutRepository repo, {
  FakePayPalHistory? history,
}) async {
  final h = await pumpCheckoutApp(
    t,
    repo,
    webView: fakePayPal(history: history),
  );
  await t.tap(find.text('Pay · RM 17.00'));
  await settle(t);
  await t.pump(const Duration(milliseconds: 400));
  expect(find.textContaining('Fake PayPal'), findsOneWidget);
  return h;
}

Future<void> _back(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await settle(t);
}

PaymentState _state(CheckoutHarness h) => h.container.read(paymentProvider);

void main() {
  group('Back', () {
    testWidgets('with history steps back inside PayPal, no dialog', (t) async {
      final repo = FakeCheckoutRepository();
      final history = FakePayPalHistory(depth: 2);
      final h = await _onPayPal(t, repo, history: history);
      await _back(t);
      expect(history.backs, 1);
      await _back(t);
      expect(history.backs, 2);
      expect(find.text('Cancel payment?'), findsNothing);
      expect(_state(h), isA<PaymentAwaitingApproval>());
      expect(repo.count('cancel:501'), 0);
    });

    testWidgets('at the first page shows the dialog', (t) async {
      final h = await _onPayPal(t, FakeCheckoutRepository());
      await _back(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
      expect(find.text('Keep paying'), findsOneWidget);
      expect(_state(h), isA<PaymentAwaitingApproval>());
    });

    testWidgets('after the history is used up, the next Back asks', (t) async {
      await _onPayPal(
        t,
        FakeCheckoutRepository(),
        history: FakePayPalHistory(depth: 1),
      );
      await _back(t);
      expect(find.text('Cancel payment?'), findsNothing);
      await _back(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
    });

    testWidgets('"Keep paying" keeps the screen and the payment', (t) async {
      final repo = FakeCheckoutRepository();
      final h = await _onPayPal(t, repo);
      await _back(t);
      await t.tap(find.text('Keep paying'));
      await settle(t);
      expect(find.text('Cancel payment?'), findsNothing);
      expect(find.textContaining('Fake PayPal'), findsOneWidget);
      expect(topPath(h.router), '/checkout/pay');
      expect(_state(h), isA<PaymentAwaitingApproval>());
      expect(repo.count('cancel:501'), 0);
    });

    testWidgets('"Cancel payment" cancels and returns to checkout', (t) async {
      final repo = FakeCheckoutRepository();
      final h = await _onPayPal(t, repo);
      await _back(t);
      await t.tap(find.text('Cancel payment'));
      await settle(t);
      await t.pump(const Duration(milliseconds: 400));
      expect(repo.count('cancel:501'), 1);
      expect(topPath(h.router), '/checkout');
      expect(find.text('Pay · RM 17.00'), findsOneWidget);
    });

    testWidgets('the close button shows the dialog even with history', (
      t,
    ) async {
      final history = FakePayPalHistory(depth: 3);
      await _onPayPal(t, FakeCheckoutRepository(), history: history);
      await t.tap(find.byTooltip('Cancel payment'));
      await settle(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
      expect(history.backs, 0);
    });

    testWidgets('is ignored while the payment is being confirmed', (t) async {
      final gate = Completer<Order>();
      final repo = FakeCheckoutRepository(onCapture: (_) => gate.future);
      final h = await _onPayPal(t, repo);
      await t.tap(find.text('Approve at PayPal'));
      await settle(t);
      await _back(t);
      expect(find.text('Confirming payment…'), findsOneWidget);
      expect(find.text('Cancel payment?'), findsNothing);
      expect(topPath(h.router), '/checkout/pay');
      gate.complete(paidOrderOf());
      await settle(t);
    });
  });

  group('cancel dialog vs payment state', () {
    testWidgets('approval while the dialog is open dismisses it', (t) async {
      final gate = Completer<Order>();
      final repo = FakeCheckoutRepository(onCapture: (_) => gate.future);
      final h = await _onPayPal(t, repo);
      await t.tap(find.byTooltip('Cancel payment'));
      await settle(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
      h.container
          .read(paymentProvider.notifier)
          .allowNavigation('$returnUrl&token=T1&PayerID=P1');
      await settle(t);
      expect(find.text('Cancel payment?'), findsNothing);
      expect(find.text('Cancel payment'), findsNothing);
      expect(find.text('Confirming payment…'), findsOneWidget);
      gate.complete(paidOrderOf());
      await settle(t);
      expect(t.takeException(), isNull);
      expect(repo.count('cancel:501'), 0);
      expect(find.text('Cancel payment?'), findsNothing);
    });

    testWidgets('cancel_url while the dialog is open dismisses it', (t) async {
      final repo = FakeCheckoutRepository();
      final h = await _onPayPal(t, repo);
      await _back(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
      h.container.read(paymentProvider.notifier).allowNavigation(cancelUrl);
      await settle(t);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Cancel payment?'), findsNothing);
      expect(t.takeException(), isNull);
      expect(topPath(h.router), '/checkout');
    });

    testWidgets('a second Back while the dialog is open adds no dialog', (
      t,
    ) async {
      await _onPayPal(t, FakeCheckoutRepository());
      await Future.wait([
        t.binding.handlePopRoute(),
        t.binding.handlePopRoute(),
      ]);
      await settle(t);
      expect(find.text('Cancel payment?'), findsOneWidget);
      await t.tap(find.text('Keep paying'));
      await settle(t);
      expect(find.text('Cancel payment?'), findsNothing);
    });
  });

  group('load error', () {
    Future<CheckoutHarness> failed(
      WidgetTester t,
      FakeCheckoutRepository repo,
    ) async {
      final h = await _onPayPal(t, repo);
      await t.tap(find.text('Fail to load'));
      await settle(t);
      return h;
    }

    testWidgets("shows Couldn't load the payment page with Retry and Cancel", (t) async {
      await failed(t, FakeCheckoutRepository());
      expect(find.text("Couldn't load the payment page"), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.textContaining('Fake PayPal'), findsNothing);
    });

    testWidgets('Retry loads the approve page again, payment untouched', (
      t,
    ) async {
      final repo = FakeCheckoutRepository();
      final h = await failed(t, repo);
      await t.tap(find.text('Retry'));
      await settle(t);
      expect(find.text('Fake PayPal $approveUrl'), findsOneWidget);
      expect(find.text("Couldn't load the payment page"), findsNothing);
      expect(_state(h), isA<PaymentAwaitingApproval>());
      expect(repo.count('create'), 1);
    });

    testWidgets('Cancel cancels the payment and returns to checkout', (
      t,
    ) async {
      final repo = FakeCheckoutRepository();
      final h = await failed(t, repo);
      await t.tap(find.text('Cancel'));
      await settle(t);
      await t.pump(const Duration(milliseconds: 400));
      expect(repo.count('cancel:501'), 1);
      expect(topPath(h.router), '/checkout');
    });
  });
}
