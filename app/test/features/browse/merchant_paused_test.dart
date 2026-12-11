import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';
import 'package:studyfuel/features/browse/merchant_details_screen.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';

import '../../helpers/pump_app.dart';
import '../../support/auth_fixtures.dart';
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/fakes.dart' show FakeAdapter;

/// 14:15 local, sent with an offset like the server does.
final _untilAt = DateTime(2026, 12, 3, 14, 15);
final _until = _untilAt.toUtc().toIso8601String();

/// The app clock, set by the test; before the pause ends unless a test moves it.
var _now = DateTime(2026, 12, 3, 14);
final _clock = clockProvider.overrideWithValue(() => _now);

Future<void> _pumpFood(WidgetTester t, {String? until}) async {
  final adapter = browseAdapter({
    'GET /v1/foods/41': (_) => jsonResponse(200, {
      'data': foodJson(merchantPaused: true, merchantPausedUntil: until),
    }),
  });
  await pumpBrowseScreen(
    t,
    const FoodDetailsScreen(id: 41),
    adapter,
    overrides: [_clock],
  );
  await settle(t);
}

SfButton _addButton(WidgetTester t) => t.widget<SfButton>(
  find.descendant(
    of: find.byType(SfBottomActionBar),
    matching: find.byType(SfButton),
  ),
);

void main() {
  setUp(() => _now = DateTime(2026, 12, 3, 14));

  group('MerchantSummary', () {
    test('parses is_paused and paused_until with an offset', () {
      final m = MerchantSummary.fromJson(
        merchantSummaryJson(
          paused: true,
          pausedUntil: '2026-12-03T14:30:00+08:00',
        ),
      );
      expect(m.isPaused, isTrue);
      expect(m.isOpenNow, isFalse);
      expect(m.pausedUntil!.toUtc(), DateTime.utc(2026, 12, 3, 6, 30));
    });

    test('older answers without the keys are not paused', () {
      final json = merchantSummaryJson()
        ..remove('is_paused')
        ..remove('paused_until');
      final m = MerchantSummary.fromJson(json);
      expect(m.isPaused, isFalse);
      expect(m.pausedUntil, isNull);
    });
  });

  group('SfMerchantCard', () {
    testWidgets('paused shows the badge instead of Open / Closed', (t) async {
      await pumpApp(
        t,
        const SfMerchantCard(
          name: 'Kopi',
          isOpen: false,
          isPaused: true,
          pausedBackAt: '14:30',
        ),
      );
      expect(find.text('Paused · back at 14:30'), findsOneWidget);
      expect(find.text('Closed'), findsNothing);
      expect(find.byIcon(Icons.pause_circle), findsOneWidget);
    });

    testWidgets('paused until reopened is just "Paused"', (t) async {
      await pumpApp(
        t,
        const SfMerchantCard(name: 'Kopi', isOpen: false, isPaused: true),
      );
      expect(find.text('Paused'), findsOneWidget);
      const card = SfMerchantCard(name: 'Kopi', isOpen: false, isPaused: true);
      expect(card.semanticLabel, 'Kopi, paused');
    });
  });

  group('merchant page', () {
    testWidgets('shows Paused with the time instead of Open', (t) async {
      final adapter = browseAdapter({
        'GET /v1/merchants/3': (_) => jsonResponse(200, {
          'data': merchantJson(paused: true, pausedUntil: _until),
        }),
      });
      await pumpBrowseScreen(
        t,
        const MerchantDetailsScreen(id: 3),
        adapter,
        overrides: [_clock],
      );
      await settle(t);
      expect(find.text('Paused · back at 2:15 PM'), findsOneWidget);
      expect(find.text('Open'), findsNothing);
      expect(find.text('Closed'), findsNothing);
    });
  });

  group('food page', () {
    testWidgets('shows the badge, disables Add to cart, says when back', (
      t,
    ) async {
      await _pumpFood(t, until: _until);
      expect(find.text('Paused · back at 2:15 PM'), findsOneWidget);
      expect(find.text('Paused, back at 2:15 PM'), findsOneWidget);
      expect(find.text('Stall paused'), findsOneWidget);
      expect(find.textContaining('Add to cart'), findsNothing);
      final button = _addButton(t);
      expect(button.label, 'Stall paused');
      expect(button.onPressed, isNull);
      final stepper = t.widget<SfQuantityStepper>(
        find.byType(SfQuantityStepper),
      );
      expect(stepper.onChanged, isNull);
    });

    testWidgets('paused until reopened has no time', (t) async {
      await _pumpFood(t);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Paused for now'), findsOneWidget);
      expect(_addButton(t).onPressed, isNull);
    });

    testWidgets('paused at 200% text does not overflow', (t) async {
      final adapter = browseAdapter({
        'GET /v1/foods/41': (_) => jsonResponse(200, {
          'data': foodJson(merchantPaused: true, merchantPausedUntil: _until),
        }),
      });
      await pumpBrowseScreen(
        t,
        const FoodDetailsScreen(id: 41),
        adapter,
        textScale: 2,
        overrides: [_clock],
      );
      await settle(t);
      expect(t.takeException(), isNull);
    });
  });

  group('pause expiry', () {
    /// The first answer is paused until 14:15; every later one is open.
    FakeAdapter adapterFor(Map<String, int> calls, {required bool food}) {
      final path = food ? 'GET /v1/foods/41' : 'GET /v1/merchants/3';
      return browseAdapter({
        path: (_) {
          final n = calls[path] = (calls[path] ?? 0) + 1;
          final paused = n == 1;
          return jsonResponse(200, {
            'data': food
                ? foodJson(
                    merchantPaused: paused,
                    merchantPausedUntil: paused ? _until : null,
                  )
                : merchantJson(
                    paused: paused,
                    pausedUntil: paused ? _until : null,
                  ),
          });
        },
      });
    }

    Future<void> advanceTo(WidgetTester t, DateTime to) async {
      final step = to.difference(_now);
      _now = to;
      await t.pump(step);
      await settle(t);
    }

    testWidgets('food page: badge and Add flip back when the pause ends', (
      t,
    ) async {
      final calls = <String, int>{};
      await pumpBrowseScreen(
        t,
        const FoodDetailsScreen(id: 41),
        adapterFor(calls, food: true),
        overrides: [_clock],
      );
      await settle(t);
      expect(_addButton(t).label, 'Stall paused');

      // One second before: still paused, nothing refetched.
      await advanceTo(t, _untilAt.subtract(const Duration(seconds: 1)));
      expect(_addButton(t).label, 'Stall paused');
      expect(find.text('Paused · back at 2:15 PM'), findsOneWidget);
      expect(calls['GET /v1/foods/41'], 1);

      // At the instant: the badge is gone and the stall is read again.
      await advanceTo(t, _untilAt);
      expect(find.textContaining('Paused'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(_addButton(t).label, startsWith('Add to cart'));
      expect(_addButton(t).onPressed, isNotNull);
      expect(calls['GET /v1/foods/41'], 2);
    });

    testWidgets('merchant page: the badge flips back when the pause ends', (
      t,
    ) async {
      final calls = <String, int>{};
      await pumpBrowseScreen(
        t,
        const MerchantDetailsScreen(id: 3),
        adapterFor(calls, food: false),
        overrides: [_clock],
      );
      await settle(t);
      expect(find.text('Paused · back at 2:15 PM'), findsOneWidget);
      await advanceTo(t, _untilAt);
      expect(find.textContaining('Paused'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    });
  });
}
