import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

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
