import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  for (final (label, mode, scale) in [
    ('light', ThemeMode.light, 1.0),
    ('dark', ThemeMode.dark, 1.0),
    ('text scale 1.3', ThemeMode.dark, 1.3),
  ]) {
    testWidgets('SfEmptyState renders in $label', (tester) async {
      await pumpApp(
        tester,
        SfEmptyState(
          icon: Icons.receipt_long,
          title: 'No orders yet',
          message: 'Your past orders will show up here once you place one.',
          actionLabel: 'Browse food',
          onAction: () {},
        ),
        themeMode: mode,
        textScale: scale,
        scrollable: false,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('title only: no message or button', (tester) async {
    await pumpApp(
      tester,
      const SfEmptyState(icon: Icons.inbox, title: 'Nothing'),
      scrollable: false,
    );
    expect(find.text('Nothing'), findsOneWidget);
    expect(find.byType(SfButton), findsNothing);
  });

  testWidgets('action fires and is >= 48dp', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SfEmptyState(
        icon: Icons.inbox,
        title: 'Nothing',
        actionLabel: 'Go',
        onAction: () => taps++,
      ),
      scrollable: false,
    );
    expectMinTarget(tester, find.byType(FilledButton));
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });
}
