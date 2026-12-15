import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/components/sf_slot_tile.dart';

import '../../helpers/pump_app.dart';

List<SfSlotOption> _times(int n, {Set<int> full = const {}}) => [
  for (var i = 0; i < n; i++)
    SfSlotOption(
      label: '${12 + i ~/ 4}:${(i % 4 * 15).toString().padLeft(2, '0')}',
      available: !full.contains(i),
    ),
];

void main() {
  testWidgets('lists every time, 3 per row on a phone, 48dp tall', (t) async {
    await pumpApp(
      t,
      SfSlotGrid(options: _times(12), selected: null, onSelected: (_) {}),
    );
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('14:45'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('12:00')).dy,
      t.getTopLeft(find.text('12:30')).dy,
    );
    expect(
      t.getTopLeft(find.text('12:45')).dy,
      greaterThan(t.getTopLeft(find.text('12:00')).dy),
    );
    for (final e in t.widgetList<SfSlotTile>(find.byType(SfSlotTile))) {
      expect(t.getSize(find.byWidget(e)).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('tapping an available time reports its index', (t) async {
    final picked = <int>[];
    await pumpApp(
      t,
      SfSlotGrid(options: _times(4), selected: null, onSelected: picked.add),
    );
    await t.tap(find.text('12:30'));
    expect(picked, [2]);
  });

  testWidgets('a full time says Full, cannot be tapped, is announced full', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final picked = <int>[];
    await pumpApp(
      t,
      SfSlotGrid(
        options: _times(4, full: {1}),
        selected: null,
        onSelected: picked.add,
      ),
    );
    expect(find.text('Full'), findsOneWidget);
    await t.tap(find.text('12:15'));
    expect(picked, isEmpty);
    expect(find.bySemanticsLabel('12:15, full'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('all full: still shown, none tappable', (t) async {
    final picked = <int>[];
    await pumpApp(
      t,
      SfSlotGrid(
        options: _times(3, full: {0, 1, 2}),
        selected: null,
        onSelected: picked.add,
      ),
    );
    expect(find.text('Full'), findsNWidgets(3));
    await t.tap(find.text('12:00'));
    expect(picked, isEmpty);
  });

  testWidgets('the selected time is marked selected for screen readers', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await pumpApp(
      t,
      SfSlotGrid(options: _times(4), selected: 1, onSelected: (_) {}),
    );
    expect(
      t.getSemantics(find.bySemanticsLabel('12:15')),
      isSemantics(isSelected: true, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('no overflow at 200% text in dark mode', (t) async {
    await pumpApp(
      t,
      SfSlotGrid(
        options: _times(12, full: {2, 5}),
        selected: 0,
        onSelected: (_) {},
      ),
      themeMode: ThemeMode.dark,
      textScale: 2.0,
    );
    expect(t.takeException(), isNull);
  });
}
