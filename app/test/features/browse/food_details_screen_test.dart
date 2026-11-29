import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/food_details_screen.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart' show GatedAdapter;
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/fakes.dart';

typedef _Routes = Map<String, ResponseBody Function(RequestOptions o)>;

_Routes _food(Map<String, dynamic> json) => {
  'GET /v1/foods/41': (_) => jsonResponse(200, {'data': json}),
};

Future<GoRouter> _pump(
  WidgetTester t, {
  int? id = 41,
  _Routes over = const {},
  Size size = portrait,
  double textScale = 1.0,
  FakeAdapter? adapter,
}) async {
  final router = await pumpBrowseScreen(
    t,
    FoodDetailsScreen(id: id),
    adapter ?? browseAdapter(over),
    size: size,
    textScale: textScale,
  );
  await settle(t);
  return router;
}

void main() {
  testWidgets('shows name, merchant, price, rating, description, tags', (
    t,
  ) async {
    await _pump(t);
    expect(find.text('Nasi Lemak 41'), findsOneWidget);
    expect(find.text('Kopi Corner (demo)'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('RM 8.50'), findsOneWidget);
    expect(find.text('4.5 (12)'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.text('Spicy'), findsOneWidget);
    expect(find.text('rice'), findsOneWidget);
    expect(find.text('Sold out'), findsNothing);
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
  });

  testWidgets('rating is hidden when the food has none', (t) async {
    await _pump(t, over: _food(foodJson(rating: null)));
    expect(find.byType(SfRatingBadge), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.textContaining(RegExp(r'\d\.\d \(')), findsNothing);
  });

  testWidgets('description is hidden when empty', (t) async {
    await _pump(t, over: _food(foodJson(description: '  ')));
    expect(find.text('Spicy'), findsNothing);
  });

  testWidgets('sold out shows a text label and a muted price', (t) async {
    await _pump(t, over: _food(foodJson(available: false)));
    expect(find.text('Sold out'), findsOneWidget);
    final price = t.widget<Text>(find.text('RM 8.50'));
    final scheme = Theme.of(t.element(find.text('RM 8.50'))).colorScheme;
    expect(price.style!.color, scheme.onSurfaceVariant);
    expect(find.byType(SfStatusPill), findsWidgets);
  });

  testWidgets('closed merchant shows Closed on the merchant row', (t) async {
    await _pump(t, over: _food(foodJson(merchantOpen: false)));
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Open'), findsNothing);
  });

  testWidgets('P3 has no add-to-cart control at all', (t) async {
    for (final available in [true, false]) {
      await _pump(t, over: _food(foodJson(available: available)));
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(SfButton), findsNothing);
      expect(find.byType(SfQuantityStepper), findsNothing);
      expect(find.textContaining('Add'), findsNothing);
      expect(find.textContaining('cart'), findsNothing);
      expect(find.byIcon(Icons.add), findsNothing);
    }
  });

  testWidgets('a broken image url falls back to the placeholder', (t) async {
    await _pump(
      t,
      over: _food(foodJson(imageUrl: 'http://127.0.0.1:1/missing.png')),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(SfImagePlaceholder), findsOneWidget);
  });

  testWidgets('merchant row opens /merchants/:id', (t) async {
    final router = await _pump(t);
    await t.tap(find.text('Kopi Corner (demo)'));
    await t.pumpAndSettle();
    expect(topPath(router), '/merchants/3');
  });

  group('states', () {
    testWidgets('loading shows a labelled skeleton', (t) async {
      final handle = t.ensureSemantics();
      final adapter = GatedAdapter(browseAdapter().handler)..hold();
      await pumpBrowseScreen(t, const FoodDetailsScreen(id: 41), adapter);
      await t.pump();
      expect(find.bySemanticsLabel('Loading food'), findsOneWidget);
      expect(find.byType(SfSkeleton), findsWidgets);
      adapter.release();
      await settle(t);
      expect(find.text('Spicy'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error shows retry that recovers', (t) async {
      var fail = true;
      await _pump(
        t,
        over: {
          'GET /v1/foods/41': (o) => fail
              ? jsonResponse(500, {'message': 'boom'})
              : jsonResponse(200, {'data': foodJson()}),
        },
      );
      expect(find.byType(SfErrorState), findsOneWidget);
      fail = false;
      await t.tap(find.text('Try again'));
      await settle(t);
      expect(find.byType(SfErrorState), findsNothing);
      expect(find.text('Spicy'), findsOneWidget);
    });

    testWidgets('404 shows the not-available state, button goes to menu', (
      t,
    ) async {
      final router = await _pump(t, id: 99);
      expect(find.text('This food is no longer available'), findsOneWidget);
      expect(find.byType(SfErrorState), findsNothing);
      await t.tap(find.text('Back to menu'));
      await t.pumpAndSettle();
      expect(topPath(router), '/student/menu');
    });

    testWidgets('non-integer id shows the same 404 state, no request', (
      t,
    ) async {
      final adapter = browseAdapter();
      await _pump(t, id: null, adapter: adapter);
      expect(find.text('This food is no longer available'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });
  });

  group('semantics', () {
    testWidgets('title is a header; merchant row is one tappable node', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await _pump(t);
      expect(
        t.getSemantics(find.text('Nasi Lemak 41')),
        matchesSemantics(label: 'Nasi Lemak 41', isHeader: true),
      );
      expectSingleNode(
        t,
        find.byType(InkWell).first,
        'Kopi Corner (demo), open, view partner',
      );
      handle.dispose();
    });

    testWidgets('rating reads as words, not just a number', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t);
      expect(
        t.getSemantics(find.byType(SfRatingBadge)),
        matchesSemantics(label: 'rating 4.5 of 5, 12 ratings'),
      );
      handle.dispose();
    });
  });

  group('stress: text scale and landscape', () {
    for (final (name, size, scale) in [
      ('2.0x', portrait, 2.0),
      ('landscape', landscape, 1.0),
      ('2.0x + landscape', landscape, 2.0),
    ]) {
      testWidgets('no overflow, tags and bottom reachable at $name', (t) async {
        await _pump(
          t,
          over: _food(foodJson(available: false)),
          size: size,
          textScale: scale,
        );
        expect(t.takeException(), isNull);
        await scrollTo(t, find.text('rice'));
        expect(find.text('rice'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });
}
