import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';

SfResultSheet _sheet(SfResultTone tone, {VoidCallback? onPrimary}) =>
    SfResultSheet(
      tone: tone,
      title: 'Handed over',
      code: 'SF-7K3Q9P',
      customer: 'Aina R.',
      items: const [(quantity: 2, name: 'Nasi Lemak Ayam')],
      primaryLabel: 'Scan next',
      onPrimary: onPrimary ?? () {},
      secondaryLabel: 'Done',
      onSecondary: () {},
    );

void main() {
  for (final tone in SfResultTone.values) {
    for (final (label, mode, scale) in [
      ('light', ThemeMode.light, 1.0),
      ('dark, text scale 2.0', ThemeMode.dark, 2.0),
    ]) {
      testWidgets('${tone.name} renders in $label', (t) async {
        await pumpApp(t, _sheet(tone), themeMode: mode, textScale: scale);
        expect(t.takeException(), isNull);
        expect(find.text('SF-7K3Q9P'), findsOneWidget);
        expect(find.text('2 x Nasi Lemak Ayam'), findsOneWidget);
      });
    }
  }

  testWidgets('primary is 56 dp and fires', (t) async {
    var taps = 0;
    await pumpApp(t, _sheet(SfResultTone.success, onPrimary: () => taps++));
    final primary = find.widgetWithText(FilledButton, 'Scan next');
    expect(t.getSize(primary).height, greaterThanOrEqualTo(56));
    await t.tap(primary);
    expect(taps, 1);
  });

  testWidgets('message only: no order block, no secondary action', (t) async {
    await pumpApp(
      t,
      SfResultSheet(
        tone: SfResultTone.error,
        title: 'No order',
        message: 'Try again.',
        primaryLabel: 'Retry',
        onPrimary: () {},
      ),
    );
    expect(find.text('Try again.'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
  });
}
