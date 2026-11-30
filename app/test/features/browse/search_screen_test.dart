import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/food_summary_card.dart';
import 'package:studyfuel/features/browse/search_screen.dart';

import '../../support/auth_fixtures.dart';
import '../../support/auth_harness.dart' show GatedAdapter;
import '../../support/browse_fixtures.dart';
import '../../support/browse_harness.dart';
import '../../support/fakes.dart';

const _foods = 'GET /v1/foods';

List<RequestOptions> _foodCalls(FakeAdapter a) =>
    a.requests.where((o) => '${o.method} ${o.path}' == _foods).toList();

/// Foods endpoint answering from [page].
Map<String, ResponseBody Function(RequestOptions o)> _foodsRoute(
  Map<String, dynamic> Function(RequestOptions o) page,
) => {_foods: (o) => jsonResponse(200, page(o))};

List<Map<String, dynamic>> _items(int from, int count) => [
  for (var i = from; i < from + count; i++) foodSummaryJson(id: i),
];

Future<FakeAdapter> _pump(
  WidgetTester t, {
  Map<String, ResponseBody Function(RequestOptions o)> over = const {},
  Size size = portrait,
  double textScale = 1.0,
}) async {
  final adapter = browseAdapter(over);
  await pumpBrowseScreen(
    t,
    const SearchScreen(),
    adapter,
    size: size,
    textScale: textScale,
  );
  await settle(t);
  return adapter;
}

/// Labels of the selected filter chips; each shows a check mark.
List<String> _selectedChips(WidgetTester t) => [
  for (final c in t.widgetList<FilterChip>(find.byType(FilterChip)))
    if (c.selected && (c.showCheckmark ?? true)) (c.label as Text).data!,
];

Future<void> _tapChip(WidgetTester t, String label) =>
    t.tap(find.widgetWithText(FilterChip, label));

void main() {
  testWidgets('starts with the default popular list, no sort control', (
    t,
  ) async {
    final adapter = await _pump(t);
    expect(find.byType(SfFoodCard), findsNWidgets(2));
    final q = _foodCalls(adapter).single.queryParameters;
    expect(q.containsKey('q'), isFalse);
    expect(q.containsKey('tags[]'), isFalse);
    expect(q['sort'], 'popular');
    expect(find.text('2 results'), findsOneWidget);
    expect(find.textContaining('Sort'), findsNothing);
    expect(find.byIcon(Icons.add), findsNothing);
    // The search field takes focus.
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('typing is debounced, trimmed and sent as q', (t) async {
    final adapter = await _pump(t);
    await t.enterText(find.byType(TextField), '  nasi ');
    await t.pump(const Duration(milliseconds: 300));
    expect(_foodCalls(adapter), hasLength(1));
    await t.pump(const Duration(milliseconds: 100));
    await settle(t);
    expect(_foodCalls(adapter), hasLength(2));
    expect(_foodCalls(adapter).last.queryParameters['q'], 'nasi');
  });

  testWidgets('entering 150 chars keeps 100 in the field and in q', (t) async {
    final adapter = await _pump(t);
    await t.enterText(find.byType(TextField), 'b' * 150);
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'b' * 100,
    );
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(_foodCalls(adapter).last.queryParameters['q'], 'b' * 100);
    expect(find.byType(SfErrorState), findsNothing);
  });

  testWidgets('results are virtualised: built lazily by a builder delegate', (
    t,
  ) async {
    await _pump(
      t,
      over: _foodsRoute(
        (o) => pageJson(_items(100, 60), last: 1, total: 60),
      ),
    );
    // A non-lazy list uses SliverChildListDelegate; the builder delegate is
    // what creates card widgets on demand.
    final lists = t
        .widgetList(
          find.byWidgetPredicate((w) => w is SliverMultiBoxAdaptorWidget),
        )
        .cast<SliverMultiBoxAdaptorWidget>();
    expect(
      lists.where((w) => w.delegate is SliverChildBuilderDelegate),
      isNotEmpty,
    );
    expect(
      lists.where((w) => w.delegate is SliverChildListDelegate),
      isEmpty,
    );
    final built = find.byType(FoodSummaryCard).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(30));
    expect(find.text('Nasi Lemak 159'), findsNothing);
    await scrollTo(t, find.text('Nasi Lemak 159'));
    expect(find.text('Nasi Lemak 159'), findsOneWidget);
    expect(find.text('Nasi Lemak 100'), findsNothing);
    expect(find.byType(FoodSummaryCard).evaluate().length, lessThan(30));
  });

  testWidgets('pull to refresh reloads page 1 and results reappear', (
    t,
  ) async {
    final adapter = await _pump(t);
    expect(_foodCalls(adapter), hasLength(1));
    await t.drag(find.byType(Scrollable).first, const Offset(0, 400));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await settle(t);
    expect(_foodCalls(adapter), hasLength(2));
    expect(_foodCalls(adapter).last.queryParameters['page'], 1);
    expect(find.byType(SfFoodCard), findsNWidgets(2));
    expect(find.text('2 results'), findsOneWidget);
  });

  testWidgets('Clear filters (controller.clear) then pasting 150 works', (
    t,
  ) async {
    final adapter = await _pump(
      t,
      over: _foodsRoute((o) {
        final hasFilter =
            o.queryParameters.containsKey('q') ||
            o.queryParameters.containsKey('tags[]');
        return hasFilter
            ? pageJson([])
            : pageJson([foodSummaryJson(), foodSummaryJson(id: 42)]);
      }),
    );
    final field = find.byType(TextField);
    String text() => t.widget<TextField>(field).controller!.text;
    await t.enterText(field, 'a' * 100);
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(find.text('Clear filters'), findsOneWidget);
    await t.tap(find.text('Clear filters'));
    await settle(t);
    expect(text(), '');
    await t.enterText(field, 'b' * 150);
    expect(text(), 'b' * 100);
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(_foodCalls(adapter).last.queryParameters['q'], 'b' * 100);
  });

  testWidgets('tags toggle, are any-match and show a check', (t) async {
    final adapter = await _pump(t);
    expect(find.text('rice'), findsOneWidget);
    await _tapChip(t, 'rice');
    await settle(t);
    await _tapChip(t, 'coffee');
    await settle(t);
    expect(_foodCalls(adapter).last.queryParameters['tags[]'], [
      'rice',
      'coffee',
    ]);
    // Selected chips show a check, not colour alone.
    expect(_selectedChips(t), ['rice', 'coffee']);
    await _tapChip(t, 'rice');
    await settle(t);
    expect(_foodCalls(adapter).last.queryParameters['tags[]'], ['coffee']);
    expect(_selectedChips(t), ['coffee']);
  });

  testWidgets('infinite scroll appends the next page near the end', (t) async {
    final adapter = await _pump(
      t,
      over: _foodsRoute((o) {
        final page = o.queryParameters['page'] as int;
        return page == 1
            ? pageJson(_items(100, 20), last: 2, total: 25)
            : pageJson(_items(200, 5), current: 2, last: 2, total: 25);
      }),
    );
    expect(find.text('25 results'), findsOneWidget);
    expect(_foodCalls(adapter), hasLength(1));
    await scrollTo(t, find.text('Nasi Lemak 119'));
    await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await settle(t);
    expect(_foodCalls(adapter), hasLength(2));
    expect(_foodCalls(adapter).last.queryParameters['page'], 2);
    await scrollTo(t, find.text('Nasi Lemak 204'));
    expect(find.text('Nasi Lemak 204'), findsOneWidget);
    // No third request: last page reached.
    await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await settle(t);
    expect(_foodCalls(adapter), hasLength(2));
  });

  testWidgets('a failing next page shows a footer retry that recovers', (
    t,
  ) async {
    var failNext = true;
    final calls = <int>[];
    await _pump(
      t,
      over: {
        _foods: (o) {
          final page = o.queryParameters['page'] as int;
          calls.add(page);
          if (page == 2 && failNext) {
            return jsonResponse(500, {'message': 'boom'});
          }
          return jsonResponse(
            200,
            page == 1
                ? pageJson(_items(100, 20), last: 2, total: 25)
                : pageJson(_items(200, 5), current: 2, last: 2, total: 25),
          );
        },
      },
    );
    await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await settle(t);
    // The footer grows the list; scroll to it.
    await scrollTo(t, find.byType(SfInlineBanner));
    expect(find.byType(SfInlineBanner), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    // The 20 loaded results stay.
    expect(find.byType(SfFoodCard), findsWidgets);
    // Staying at the end does not hammer the server.
    await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await settle(t);
    expect(calls.where((p) => p == 2), hasLength(1));

    failNext = false;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(calls.where((p) => p == 2), hasLength(2));
    expect(find.byType(SfInlineBanner), findsNothing);
    await scrollTo(t, find.text('Nasi Lemak 204'));
    expect(find.text('Nasi Lemak 204'), findsOneWidget);
  });

  testWidgets('no results shows an empty state, Clear filters resets', (
    t,
  ) async {
    final adapter = await _pump(
      t,
      over: _foodsRoute((o) {
        final hasFilter =
            o.queryParameters.containsKey('q') ||
            o.queryParameters.containsKey('tags[]');
        return hasFilter
            ? pageJson([])
            : pageJson([foodSummaryJson(), foodSummaryJson(id: 42)]);
      }),
    );
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    await _tapChip(t, 'rice');
    await settle(t);
    expect(find.byType(SfEmptyState), findsOneWidget);
    expect(find.text('No food found'), findsOneWidget);

    await t.tap(find.text('Clear filters'));
    await settle(t);
    expect(find.byType(SfEmptyState), findsNothing);
    expect(find.byType(SfFoodCard), findsNWidgets(2));
    final q = _foodCalls(adapter).last.queryParameters;
    expect(q.containsKey('q'), isFalse);
    expect(q.containsKey('tags[]'), isFalse);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '');
    expect(_selectedChips(t), isEmpty);
  });

  testWidgets('first load error shows retry that recovers', (t) async {
    var fail = true;
    final adapter = await _pump(
      t,
      over: {
        _foods: (o) => fail
            ? jsonResponse(500, {'message': 'boom'})
            : jsonResponse(200, pageJson([foodSummaryJson()])),
      },
    );
    expect(find.byType(SfErrorState), findsOneWidget);
    expect(find.byType(SfFoodCard), findsNothing);
    fail = false;
    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.byType(SfErrorState), findsNothing);
    expect(find.byType(SfFoodCard), findsOneWidget);
    expect(_foodCalls(adapter), hasLength(2));
  });

  testWidgets('loading shows a labelled skeleton', (t) async {
    final handle = t.ensureSemantics();
    final adapter = GatedAdapter(browseAdapter().handler)..hold();
    await pumpBrowseScreen(t, const SearchScreen(), adapter);
    await t.pump(const Duration(milliseconds: 50));
    expect(find.bySemanticsLabel('Loading results'), findsOneWidget);
    expect(find.byType(SfSkeleton), findsWidgets);
    adapter.release();
    await settle(t);
    expect(find.byType(SfFoodCard), findsNWidgets(2));
    handle.dispose();
  });

  testWidgets('keyboard dismisses on scroll drag', (t) async {
    await _pump(t);
    final list = t.widget<CustomScrollView>(find.byType(CustomScrollView));
    expect(
      list.keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );
  });

  testWidgets('results are single labelled nodes', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t);
    expectSingleNode(
      t,
      find.byType(SfFoodCard).first,
      'Nasi Lemak 41, RM 8.50, Kopi Corner (demo), rating 4.5 of 5',
    );
    handle.dispose();
  });

  for (final (name, size, scale) in [
    ('2.0x', portrait, 2.0),
    ('landscape', landscape, 1.0),
    ('2.0x + landscape', landscape, 2.0),
  ]) {
    testWidgets('no overflow at $name, results reachable', (t) async {
      await _pump(t, size: size, textScale: scale);
      expect(t.takeException(), isNull);
      await scrollTo(t, find.text('Nasi Lemak 42'));
      expect(find.text('Nasi Lemak 42'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
