import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfListRow',
    () => SfListRow(
      icon: Icons.brightness_6_outlined,
      label: 'Appearance',
      value: 'System default',
      onTap: () {},
    ),
  );

  testWidgets('shows icon, label, value and a chevron; taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SfListRow(
        icon: Icons.lock_outline,
        label: 'Change password',
        value: 'Soon',
        onTap: () => taps++,
      ),
    );
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Soon'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.byType(SfListRow));
    expect(taps, 1);
  });

  testWidgets('is at least 48dp tall', (tester) async {
    await pumpApp(
      tester,
      SfListRow(icon: Icons.help_outline, label: 'FAQ', onTap: () {}),
    );
    expectMinTarget(tester, find.byType(InkWell));
  });

  testWidgets('one semantics node: button, "label, value"', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      SfListRow(
        icon: Icons.brightness_6_outlined,
        label: 'Appearance',
        value: 'Dark',
        onTap: () {},
      ),
    );
    expect(
      tester.getSemantics(find.byType(SfListRow)),
      matchesSemantics(label: 'Appearance, Dark', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('destructive: error colour and no chevron', (tester) async {
    await pumpApp(
      tester,
      SfListRow(
        icon: Icons.logout,
        label: 'Log out',
        destructive: true,
        onTap: () {},
      ),
    );
    final color = Theme.of(tester.element(find.text('Log out'))).colorScheme.error;
    expect(tester.widget<Text>(find.text('Log out')).style?.color, color);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  // Ahem glyphs are full-em squares, so only a SHORT value is narrower than
  // its half of the row, as real fonts are. That is the case that regressed.
  for (final width in [360.0, 320.0]) {
    testWidgets('chevrons share one right edge at ${width.toInt()}dp', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            SfListRow(icon: Icons.person_outline, label: 'Edit profile', onTap: () {}),
            SfListRow(
              icon: Icons.brightness_6_outlined,
              label: 'Appearance',
              value: 'Dark',
              onTap: () {},
            ),
            SfListRow(
              icon: Icons.help_outline,
              label: 'A rather long label that has to wrap',
              value: 'A very long value that must wrap or shrink instead of overflowing',
              onTap: () {},
            ),
          ],
        ),
      );
      tester.view.physicalSize = Size(width, 800);
      await tester.pump();
      expect(tester.takeException(), isNull);
      final edges = tester
          .widgetList(find.byIcon(Icons.chevron_right))
          .map((w) => tester.getTopRight(find.byWidget(w)).dx)
          .toList();
      final rowRight = tester.getTopRight(find.byType(Column).first).dx;
      expect(edges, hasLength(3));
      for (final e in edges) {
        expect(e, rowRight - SfSpacing.lg, reason: 'chevron right edges: $edges');
      }
    });
  }

  testWidgets('a long label wraps at 200% text without overflow', (tester) async {
    await pumpApp(
      tester,
      SfListRow(
        icon: Icons.help_outline,
        label: 'A really rather long setting label that has to wrap',
        value: 'System default',
        onTap: () {},
      ),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });
}
