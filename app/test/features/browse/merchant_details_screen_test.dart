import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/merchant_details_screen.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart' show GatedAdapter;
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/fakes.dart';

typedef _Routes = Map<String, ResponseBody Function(RequestOptions o)>;

Future<FakeAdapter> _pump(
  WidgetTester t, {
  int? id = 3,
  _Routes over = const {},
  Size size = portrait,
  double textScale = 1.0,
}) async {
  final adapter = browseAdapter(over);
  await pumpBrowseScreen(
    t,
    MerchantDetailsScreen(id: id),
    adapter,
    size: size,
    textScale: textScale,
  );
  await settle(t);
  return adapter;
}

_Routes _merchant(Map<String, dynamic> json) => {
  'GET /v1/merchants/3': (_) => jsonResponse(200, {'data': json}),
};

void main() {
  testWidgets('shows name, tags, status, description, hours, contact, food', (
    t,
  ) async {
    await _pump(
      t,
      over: _merchant(
        merchantJson(phone: '+60312345678', email: 'kopi@example.test'),
      ),
    );
    expect(find.text('Kopi Corner (demo)').first, findsOneWidget);
    expect(find.text('coffee'), findsOneWidget);
    expect(find.text('breakfast'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Coffee and toast'), findsOneWidget);

    // Hours: open days only, weekday names, break row when present.
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('Wed'), findsNothing);
    expect(find.text('08:00–17:00'), findsNWidgets(2));
    expect(find.text('Break 13:00–14:00'), findsOneWidget);

    expect(find.text('+60312345678'), findsOneWidget);
    expect(find.text('kopi@example.test'), findsOneWidget);
    expect(find.text('Block B, ground floor'), findsOneWidget);
    expect(find.byType(SfInfoRow), findsNWidgets(3));

    expect(find.byType(SfFoodCard), findsNWidgets(2));
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('foods are requested by merchant, sorted by name', (t) async {
    final adapter = await _pump(t);
    final q = adapter.requests
        .firstWhere((o) => o.path == '/v1/foods')
        .queryParameters;
    expect((q['merchant_id'], q['sort'], q['per_page']), (3, 'name', 50));
  });

  testWidgets('closed merchant shows Closed, never "on break"', (t) async {
    await _pump(t, over: _merchant(merchantJson(open: false)));
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.textContaining('on break', findRichText: true), findsNothing);
  });

  testWidgets('absent contact rows and description are hidden', (t) async {
    await _pump(
      t,
      over: _merchant(
        merchantJson(
          phone: null,
          address: null,
          description: null,
          // Blank strings count as absent too.
          email: '  ',
        ),
      ),
    );
    expect(find.byType(SfInfoRow), findsNothing);
    expect(find.text('Contact'), findsNothing);
    expect(find.text('Coffee and toast'), findsNothing);
  });

  testWidgets('no hours rows shows a short message', (t) async {
    await _pump(t, over: _merchant(merchantJson(hours: [])));
    expect(find.text('Opening hours are not available.'), findsOneWidget);
    expect(find.byType(SfHoursTable), findsNothing);
  });

  testWidgets('does not compute today or highlight a day', (t) async {
    await _pump(t);
    expect(find.textContaining('Today'), findsNothing);
    expect(find.textContaining('today'), findsNothing);
  });

  testWidgets('merchant with no food shows an empty message', (t) async {
    await _pump(
      t,
      over: {'GET /v1/foods': (_) => jsonResponse(200, pageJson([]))},
    );
    expect(find.text('This shop has no food listed yet.'), findsOneWidget);
  });

  testWidgets('foods failing keeps the page, retry recovers', (t) async {
    var fail = true;
    await _pump(
      t,
      over: {
        'GET /v1/foods': (_) => fail
            ? jsonResponse(500, {'message': 'boom'})
            : jsonResponse(200, pageJson([foodSummaryJson()])),
      },
    );
    expect(find.text('Kopi Corner (demo)'), findsOneWidget);
    expect(find.byType(SfInlineBanner), findsOneWidget);
    fail = false;
    await scrollTo(t, find.text('Try again'));
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.byType(SfFoodCard), findsOneWidget);
  });

  testWidgets('tapping a food pushes /foods/:id', (t) async {
    final router = await pumpBrowseScreenFor(t);
    await scrollTo(t, find.text('Nasi Lemak 41'));
    await t.tap(find.text('Nasi Lemak 41'));
    await t.pumpAndSettle();
    expect(topPath(router), '/foods/41');
  });

  group('states', () {
    testWidgets('loading shows a labelled skeleton', (t) async {
      final handle = t.ensureSemantics();
      final adapter = GatedAdapter(browseAdapter().handler)..hold();
      await pumpBrowseScreen(t, const MerchantDetailsScreen(id: 3), adapter);
      await t.pump();
      expect(find.bySemanticsLabel('Loading partner'), findsOneWidget);
      expect(find.byType(SfSkeleton), findsWidgets);
      adapter.release();
      await settle(t);
      expect(find.text('Coffee and toast'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error shows retry that recovers', (t) async {
      var fail = true;
      await _pump(
        t,
        over: {
          'GET /v1/merchants/3': (o) => fail
              ? jsonResponse(500, {'message': 'boom'})
              : jsonResponse(200, {'data': merchantJson()}),
        },
      );
      expect(find.byType(SfErrorState), findsOneWidget);
      fail = false;
      await t.tap(find.text('Try again'));
      await settle(t);
      expect(find.byType(SfErrorState), findsNothing);
      expect(find.text('Coffee and toast'), findsOneWidget);
    });

    testWidgets('404 shows the not-available state, button goes to menu', (
      t,
    ) async {
      final router = await pumpBrowseScreenFor(t, id: 99);
      expect(find.text('This shop is no longer available'), findsOneWidget);
      expect(find.byType(SfErrorState), findsNothing);
      await t.tap(find.text('Back to menu'));
      await t.pumpAndSettle();
      expect(topPath(router), '/student/menu');
    });

    testWidgets('non-integer id shows the same 404 state, no request', (
      t,
    ) async {
      final adapter = await _pump(t, id: null);
      expect(find.text('This shop is no longer available'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });
  });

  group('semantics', () {
    testWidgets('title is a header, status and rows are single nodes', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await _pump(t, over: _merchant(merchantJson(phone: '+60312345678')));
      expect(
        t.getSemantics(find.text('Kopi Corner (demo)').first),
        matchesSemantics(label: 'Kopi Corner (demo)', isHeader: true),
      );
      expect(
        t.getSemantics(find.text('Open')),
        matchesSemantics(label: 'Open'),
      );
      // Label and value merge into one node (a read-only selectable field).
      final phone = t.getSemantics(find.byType(SfInfoRow).first);
      expect((phone.label, phone.value), ('Phone', '+60312345678'));
      expect(
        t.getSemantics(find.text('Mon')),
        matchesSemantics(label: 'Mon\n08:00–17:00\nBreak 13:00–14:00'),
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
      testWidgets('no overflow, contact and food reachable at $name', (
        t,
      ) async {
        await _pump(
          t,
          over: _merchant(merchantJson(phone: '+60312345678')),
          size: size,
          textScale: scale,
        );
        expect(t.takeException(), isNull);
        await scrollTo(t, find.text('Nasi Lemak 42'));
        expect(find.text('Nasi Lemak 42'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });
}

/// Pumps the screen with the default adapter and returns the router (for
/// navigation checks).
Future<GoRouter> pumpBrowseScreenFor(WidgetTester t, {int id = 3}) async {
  final router = await pumpBrowseScreen(
    t,
    MerchantDetailsScreen(id: id),
    browseAdapter(),
  );
  await settle(t);
  return router;
}
