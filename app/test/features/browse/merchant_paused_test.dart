import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';
import 'package:studyfuel/features/browse/merchant_details_screen.dart';

import '../../helpers/pump_app.dart';
import '../../support/auth_fixtures.dart';
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';

/// 14:15 local, sent with an offset like the server does.
final _until = DateTime(2026, 12, 3, 14, 15).toUtc().toIso8601String();

Future<void> _pumpFood(WidgetTester t, {String? until}) async {
  final adapter = browseAdapter({
    'GET /v1/foods/41': (_) => jsonResponse(200, {
      'data': foodJson(merchantPaused: true, merchantPausedUntil: until),
    }),
  });
  await pumpBrowseScreen(t, const FoodDetailsScreen(id: 41), adapter);
  await settle(t);
}

SfButton _addButton(WidgetTester t) => t.widget<SfButton>(
  find.descendant(
    of: find.byType(SfBottomActionBar),
    matching: find.byType(SfButton),
  ),
);

void main() {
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
      await pumpBrowseScreen(t, const MerchantDetailsScreen(id: 3), adapter);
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
      );
      await settle(t);
      expect(t.takeException(), isNull);
    });
  });
}
