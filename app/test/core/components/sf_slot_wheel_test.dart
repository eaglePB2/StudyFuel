import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

import '../../helpers/pump_app.dart';

List<SfSlotOption> _times(int n, {Set<int> full = const {}}) => [
  for (var i = 0; i < n; i++)
    SfSlotOption(
      label: '${12 + i ~/ 4}:${(i % 4 * 15).toString().padLeft(2, '0')}',
      available: !full.contains(i),
    ),
];

Future<void> _pump(
  WidgetTester t,
  List<SfSlotOption> options, {
  int? selected,
  required void Function(int) onSelected,
  bool reduceMotion = false,
  double textScale = 1.0,
  ThemeMode themeMode = ThemeMode.light,
}) => pumpApp(
  t,
  MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: SfSlotWheel(
      options: options,
      selected: selected,
      onSelected: onSelected,
    ),
  ),
  textScale: textScale,
  themeMode: themeMode,
);

void main() {
  testWidgets('shows a few rows, 48dp tall, and does not auto-commit', (
    t,
  ) async {
    final picked = <int>[];
    await _pump(t, _times(12), onSelected: picked.add);
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('14:45'), findsNothing);
    expect(t.getSize(find.byType(SfSlotWheel)).height, 5 * 48);
    await t.pumpAndSettle();
    expect(picked, isEmpty);
  });

  testWidgets('tapping an available row selects it once', (t) async {
    final picked = <int>[];
    await _pump(t, _times(4), onSelected: picked.add);
    await t.tap(find.text('12:30'));
    await t.pumpAndSettle();
    expect(picked, [2]);
  });

  testWidgets('tapping the centred uncommitted row commits it', (t) async {
    final picked = <int>[];
    await _pump(t, _times(4), onSelected: picked.add);
    await t.tap(find.text('12:00'));
    await t.pumpAndSettle();
    expect(picked, [0]);
  });

  testWidgets('a full row says Full and tapping it does nothing', (t) async {
    final picked = <int>[];
    await _pump(t, _times(4, full: {1}), onSelected: picked.add);
    expect(find.text('Full'), findsOneWidget);
    await t.tap(find.text('12:15'));
    await t.pumpAndSettle();
    expect(picked, isEmpty);
  });

  testWidgets('dragging onto a full row settles on an available one', (
    t,
  ) async {
    final picked = <int>[];
    await _pump(t, _times(5, full: {1}), onSelected: picked.add);
    await t.drag(find.byType(ListWheelScrollView), const Offset(0, -48));
    await t.pumpAndSettle();
    expect(picked, [2]); // tie between 0 and 2 goes to the later time
  });

  testWidgets('all full: nothing is ever reported', (t) async {
    final picked = <int>[];
    await _pump(t, _times(3, full: {0, 1, 2}), onSelected: picked.add);
    await t.tap(find.text('12:15'));
    await t.drag(find.byType(ListWheelScrollView), const Offset(0, -48));
    await t.pumpAndSettle();
    expect(find.text('Full'), findsNWidgets(3));
    expect(picked, isEmpty);
  });

  testWidgets('one slot works', (t) async {
    final picked = <int>[];
    await _pump(t, _times(1), onSelected: picked.add);
    expect(t.getSize(find.byType(SfSlotWheel)).height, 48);
    await t.tap(find.text('12:00'));
    await t.pumpAndSettle();
    expect(picked, [0]);
  });

  testWidgets('empty list renders nothing', (t) async {
    await _pump(t, const [], onSelected: (_) {});
    expect(t.getSize(find.byType(SfSlotWheel)), Size.zero);
  });

  testWidgets('semantics: group value, row labels, increase and decrease', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final picked = <int>[];
    await _pump(t, _times(4, full: {1}), selected: 2, onSelected: picked.add);
    final group = find.semantics.byLabel('Pickup times');
    expect(
      t.getSemantics(find.bySemanticsLabel('Pickup times')).value,
      '12:30',
    );
    expect(find.bySemanticsLabel('12:00, available'), findsOneWidget);
    expect(find.bySemanticsLabel('12:15, full'), findsOneWidget);
    expect(
      t.getSemantics(find.bySemanticsLabel('12:30, available')),
      isSemantics(isSelected: true, isButton: true),
    );
    t.semantics.performAction(group, SemanticsAction.increase);
    await t.pumpAndSettle();
    expect(picked, [3]);
    t.semantics.performAction(group, SemanticsAction.decrease);
    await t.pumpAndSettle();
    expect(picked, [3, 0]); // skips the full 12:15
    handle.dispose();
  });

  testWidgets('value says none chosen before a choice', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, _times(3), onSelected: (_) {});
    expect(
      t.getSemantics(find.bySemanticsLabel('Pickup times')).value,
      'none chosen',
    );
    handle.dispose();
  });

  testWidgets('200% text: no overflow, rows at least 48dp', (t) async {
    await _pump(
      t,
      _times(12, full: {2, 5}),
      selected: 0,
      onSelected: (_) {},
      textScale: 2.0,
    );
    expect(t.takeException(), isNull);
    expect(
      t.getSize(find.byType(SfSlotWheel)).height,
      greaterThanOrEqualTo(5 * 48),
    );
  });

  testWidgets('reduced motion still selects', (t) async {
    final picked = <int>[];
    await _pump(
      t,
      _times(5, full: {1}),
      onSelected: picked.add,
      reduceMotion: true,
    );
    await t.tap(find.text('12:30'));
    await t.pumpAndSettle();
    expect(picked, [2]);
  });

  bool centred(WidgetTester t, String label) =>
      (t.getCenter(find.text(label)).dy -
              t.getCenter(find.byType(SfSlotWheel)).dy)
          .abs() <
      1;

  group('re-seeks when options or selection change', () {
    testWidgets('open row becomes full: centre moves, nothing committed', (
      t,
    ) async {
      final picked = <int>[];
      await _pump(t, _times(3), onSelected: picked.add);
      await _pump(t, _times(3, full: {0}), onSelected: picked.add);
      await t.pumpAndSettle();
      expect(centred(t, '12:15'), isTrue);
      expect(picked, isEmpty);
    });

    testWidgets('empty to non-empty seeks the first available', (t) async {
      final picked = <int>[];
      await _pump(t, const [], onSelected: picked.add);
      await _pump(t, _times(3, full: {0}), onSelected: picked.add);
      await t.pumpAndSettle();
      expect(centred(t, '12:15'), isTrue);
      expect(picked, isEmpty);
    });

    testWidgets('selected to null with that row now full', (t) async {
      final picked = <int>[];
      await _pump(t, _times(4), selected: 1, onSelected: picked.add);
      await _pump(t, _times(4, full: {0, 1}), onSelected: picked.add);
      await t.pumpAndSettle();
      expect(centred(t, '12:30'), isTrue);
      expect(picked, isEmpty);
    });

    testWidgets('external selection change scrolls there', (t) async {
      await _pump(t, _times(5), selected: 0, onSelected: (_) {});
      await _pump(t, _times(5), selected: 3, onSelected: (_) {});
      await t.pumpAndSettle();
      expect(centred(t, '12:45'), isTrue);
    });

    testWidgets('list shrinking below the centre does not throw', (t) async {
      await _pump(t, _times(8), selected: 6, onSelected: (_) {});
      await _pump(t, _times(2), selected: 1, onSelected: (_) {});
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(centred(t, '12:15'), isTrue);
    });
  });

  testWidgets('a fling onto a full row settles on an available one', (t) async {
    final picked = <int>[];
    await _pump(t, _times(8, full: {2, 3, 4}), onSelected: picked.add);
    await t.fling(find.byType(ListWheelScrollView), const Offset(0, -100), 300);
    await t.pumpAndSettle();
    expect(picked, hasLength(1));
    expect({2, 3, 4}.contains(picked.single), isFalse);
  });

  testWidgets('a drag that does not move reports nothing', (t) async {
    final picked = <int>[];
    await _pump(t, _times(4), onSelected: picked.add);
    await t.drag(find.byType(ListWheelScrollView), const Offset(0, -20));
    await t.pumpAndSettle();
    expect(picked, isEmpty);
  });

  testWidgets('builds under the partner theme', (t) async {
    await pumpApp(
      t,
      Theme(
        data: SfTheme.partnerLight(),
        child: SfSlotWheel(
          options: _times(4, full: {1}),
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('builds in dark mode', (t) async {
    await _pump(
      t,
      _times(6, full: {1}),
      selected: 0,
      onSelected: (_) {},
      themeMode: ThemeMode.dark,
    );
    expect(t.takeException(), isNull);
  });
}
