import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/checkout/data/checkout_repository.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';

import '../../support/browse_harness.dart';
import '../../support/checkout_fixtures.dart';
import '../../support/checkout_harness.dart';

const _pay = 'Pay · RM 17.00';

final _slot1230 = DateTime.utc(2026, 12, 13, 4, 30); // 12:30 +08:00
final _slot1300 = DateTime.utc(2026, 12, 13, 5); // 13:00 +08:00

Quote _quote([List<Map<String, dynamic>>? slots]) => quoteOf(
  slots:
      slots ??
      [slotJson(12, 30), slotJson(12, 45, available: false), slotJson(13, 0)],
);

FakeCheckoutRepository _repo({List<Map<String, dynamic>>? slots}) =>
    FakeCheckoutRepository(onQuote: (_) async => _quote(slots));

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await settle(t);
  await t.pump(const Duration(milliseconds: 400));
}

SfButton _payButton(WidgetTester t) => t.widget<SfButton>(
  find.byWidgetPredicate((w) => w is SfButton && w.label.startsWith('Pay ·')),
);

void main() {
  testWidgets('ASAP is preselected and behaves as before', (t) async {
    final repo = _repo();
    await pumpCheckoutApp(t, repo);
    expect(find.text('Ready about 30 min after payment'), findsOneWidget);
    expect(find.byType(SfSlotWheel), findsNothing);
    expect(find.text('Choose a time'), findsNothing);
    expect(_payButton(t).onPressed, isNotNull);
    await _tap(t, _pay);
    expect(repo.pickups, [null]);
  });

  testWidgets('Pick a time selects the first free slot; pay is enabled', (
    t,
  ) async {
    final repo = _repo();
    await pumpCheckoutApp(t, repo);
    await _tap(t, 'Pick a time');
    expect(find.byType(SfSlotWheel), findsOneWidget);
    expect(find.text('Ready about 30 min after payment'), findsNothing);
    expect(find.text('Choose a time'), findsNothing);
    expect(find.text('Pickup at 12:30'), findsOneWidget);
    expect(_payButton(t).onPressed, isNotNull);
    expect(t.widget<SfSlotWheel>(find.byType(SfSlotWheel)).selected, 0);
    await _tap(t, _pay);
    expect(repo.pickups, [_slot1230]);
  });

  testWidgets('first slot full: the first free one is selected', (t) async {
    await pumpCheckoutApp(
      t,
      _repo(
        slots: [
          slotJson(12, 30, available: false),
          slotJson(12, 45),
          slotJson(13, 0),
        ],
      ),
    );
    await _tap(t, 'Pick a time');
    expect(find.text('Pickup at 12:45'), findsOneWidget);
    expect(t.widget<SfSlotWheel>(find.byType(SfSlotWheel)).selected, 1);
  });

  testWidgets('a re-quote with no choice yet picks the first free slot', (
    t,
  ) async {
    var slots = [slotJson(12, 30, available: false)];
    final repo = FakeCheckoutRepository(
      onQuote: (_) async => quoteOf(slots: slots),
    );
    final h = await pumpCheckoutApp(t, repo);
    await _tap(t, 'Pick a time');
    expect(_payButton(t).onPressed, isNull);
    slots = [slotJson(12, 30, available: false), slotJson(12, 45)];
    await h.container.read(checkoutQuoteProvider.notifier).refresh();
    await settle(t);
    expect(find.text('Pickup at 12:45'), findsOneWidget);
    expect(_payButton(t).onPressed, isNotNull);
  });

  testWidgets('choosing a time enables pay, shows it and sends it', (t) async {
    final repo = _repo();
    await pumpCheckoutApp(t, repo);
    await _tap(t, 'Pick a time');
    await _tap(t, '12:30');
    expect(find.text('Pickup at 12:30'), findsOneWidget);
    expect(_payButton(t).onPressed, isNotNull);
    await _tap(t, _pay);
    expect(repo.pickups, [_slot1230]);
  });

  testWidgets('a full slot is shown as Full and cannot be chosen', (t) async {
    await pumpCheckoutApp(t, _repo());
    await _tap(t, 'Pick a time');
    expect(find.text('Full'), findsOneWidget);
    await _tap(t, '12:45');
    expect(find.text('Pickup at 12:30'), findsOneWidget);
    expect(_payButton(t).onPressed, isNotNull);
  });

  testWidgets('the choice survives a trip back to ASAP', (t) async {
    final repo = _repo();
    await pumpCheckoutApp(t, repo);
    await _tap(t, 'Pick a time');
    await _tap(t, '13:00');
    expect(find.text('Pickup at 13:00'), findsOneWidget);
    await _tap(t, 'ASAP');
    expect(find.text('Ready about 30 min after payment'), findsOneWidget);
    expect(find.text('Pickup at 13:00'), findsNothing);
    await _tap(t, 'Pick a time');
    expect(find.text('Pickup at 13:00'), findsOneWidget);
    await _tap(t, _pay);
    expect(repo.pickups, [_slot1300]);
  });

  testWidgets('every slot full: wheel still shown, all disabled', (t) async {
    await pumpCheckoutApp(
      t,
      _repo(
        slots: [
          slotJson(12, 30, available: false),
          slotJson(12, 45, available: false),
        ],
      ),
    );
    await _tap(t, 'Pick a time');
    expect(find.text('Full'), findsNWidgets(2));
    expect(find.text('Choose a time'), findsOneWidget);
    expect(_payButton(t).onPressed, isNull);
    expect(t.widget<SfSlotWheel>(find.byType(SfSlotWheel)).selected, isNull);
  });

  testWidgets('no slots: Pick a time is disabled and says why', (t) async {
    await pumpCheckoutApp(t, _repo(slots: const []));
    expect(
      find.text(
        'No pickup times left today. Order ASAP or come back tomorrow.',
      ),
      findsOneWidget,
    );
    final control = t.widget<SfRangeControl>(find.byType(SfRangeControl));
    expect(control.disabled, {1});
    await t.tap(find.text('Pick a time'), warnIfMissed: false);
    await settle(t);
    expect(find.byType(SfSlotWheel), findsNothing);
    expect(_payButton(t).onPressed, isNotNull);
  });

  testWidgets('a re-quote that drops the chosen slot moves to the first', (
    t,
  ) async {
    var slots = [slotJson(12, 30), slotJson(13, 0)];
    final repo = FakeCheckoutRepository(
      onQuote: (_) async => quoteOf(slots: slots),
    );
    final h = await pumpCheckoutApp(t, repo);
    await _tap(t, 'Pick a time');
    await _tap(t, '12:30');
    slots = [slotJson(13, 0)];
    await h.container.read(checkoutQuoteProvider.notifier).refresh();
    await settle(t);
    expect(find.text('12:30'), findsNothing);
    expect(find.text('Pickup at 13:00'), findsOneWidget);
    expect(_payButton(t).onPressed, isNotNull);
  });

  group('slot_unavailable', () {
    testWidgets('at create: banner, fresh grid, cart kept, pick again', (
      t,
    ) async {
      var first = true;
      final repo = FakeCheckoutRepository(
        onQuote: (_) async => _quote(),
        onCreate: (_) async {
          if (first) {
            first = false;
            throw SlotUnavailableException(quoteOf(slots: [slotJson(13, 0)]));
          }
          return createdOrderOf();
        },
      );
      final h = await pumpCheckoutApp(t, repo);
      await _tap(t, 'Pick a time');
      await _tap(t, '12:30');
      await _tap(t, _pay);
      expect(topPath(h.router), '/checkout');
      expect(
        find.text('That time was just taken. Pick another time.'),
        findsOneWidget,
      );
      expect(find.text('12:30'), findsNothing);
      expect(find.text('Pickup at 13:00'), findsOneWidget);
      expect(h.cart.isEmpty, isFalse);

      await _tap(t, _pay);
      expect(repo.pickups, [_slot1230, _slot1300]);
      expect(topPath(h.router), '/checkout/pay');
    });

    testWidgets('at capture: back to checkout, not charged, grid refreshed', (
      t,
    ) async {
      var quotes = 0;
      final repo = FakeCheckoutRepository(
        onQuote: (_) async => quoteOf(
          slots: ++quotes == 1
              ? [slotJson(12, 30), slotJson(13, 0)]
              : [slotJson(13, 0)],
        ),
        onCapture: (_) async => throw const SlotUnavailableException(),
      );
      final h = await pumpCheckoutApp(t, repo);
      await _tap(t, 'Pick a time');
      await _tap(t, '12:30');
      await _tap(t, _pay);
      await _tap(t, 'Approve at PayPal');
      expect(topPath(h.router), '/checkout');
      expect(
        find.text(
          'That time was just taken. You were not charged. Pick another time.',
        ),
        findsOneWidget,
      );
      expect(repo.count('quote'), 2);
      expect(find.text('12:30'), findsNothing);
      expect(find.text('Pickup at 13:00'), findsOneWidget);
      expect(h.cart.isEmpty, isFalse);
      expect(find.byType(SfInlineBanner), findsOneWidget);
    });
  });
}
