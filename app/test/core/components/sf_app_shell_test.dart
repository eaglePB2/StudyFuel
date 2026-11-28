import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_app_shell.dart';
import 'package:studyfuel/core/components/sf_nav_destination.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

const _dests = [
  SfNavDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'One',
  ),
  SfNavDestination(
    icon: Icons.list_outlined,
    selectedIcon: Icons.list,
    label: 'Two',
    badgeCount: 3,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  double width, {
  bool twoPane = false,
  ValueChanged<int>? onSelect,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: SfTheme.light(),
      home: SfAppShell(
        destinations: _dests,
        selectedIndex: 0,
        onSelect: onSelect ?? (_) {},
        twoPane: twoPane,
        body: const Text('LIST'),
      ),
    ),
  );
}

void main() {
  testWidgets('bottom bar at 390dp', (t) async {
    await _pump(t, 390);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('rail with labels at 700dp', (t) async {
    await _pump(t, 700);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Select an item to see details'), findsNothing);
  });

  testWidgets('two-pane at 1000dp only when requested', (t) async {
    await _pump(t, 1000, twoPane: true);
    expect(find.text('LIST'), findsOneWidget);
    expect(find.text('Select an item to see details'), findsOneWidget);
  });

  testWidgets('no second pane at 700dp even when requested', (t) async {
    await _pump(t, 700, twoPane: true);
    expect(find.text('Select an item to see details'), findsNothing);
  });

  testWidgets('tap calls onSelect', (t) async {
    int? picked;
    await _pump(t, 390, onSelect: (i) => picked = i);
    await t.tap(find.text('Two'));
    expect(picked, 1);
  });

  testWidgets('badge shows count', (t) async {
    await _pump(t, 390);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('bar targets are at least 48dp', (t) async {
    await _pump(t, 390);
    final targets = find.byType(NavigationDestination);
    expect(targets, findsNWidgets(2));
    for (final target in targets.evaluate()) {
      final size = t.getSize(find.byWidget(target.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('rail targets are at least 48dp', (t) async {
    await _pump(t, 700);
    // Destinations are stacked, so label spacing bounds each target height.
    final gap =
        t.getCenter(find.text('Two')).dy - t.getCenter(find.text('One')).dy;
    expect(gap, greaterThanOrEqualTo(48));
    expect(
      t.getSize(find.byType(NavigationRail)).width,
      greaterThanOrEqualTo(48),
    );
  });
}
