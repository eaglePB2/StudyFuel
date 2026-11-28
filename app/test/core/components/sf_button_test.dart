import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfButton',
    () => const Column(
      children: [
        SfButton(label: 'A fairly long button label here', onPressed: null),
        SfButton(
          label: 'Icon',
          icon: Icons.add,
          onPressed: null,
          variant: SfButtonVariant.tonal,
        ),
      ],
    ),
  );

  for (final v in SfButtonVariant.values) {
    testWidgets('${v.name} fires callback and is >= 48dp', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        SfButton(label: 'Go', variant: v, onPressed: () => taps++),
      );
      expectMinTarget(tester, find.bySubtype<ButtonStyleButton>());
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });
  }

  testWidgets('disabled does not fire', (tester) async {
    await pumpApp(tester, const SfButton(label: 'Go', onPressed: null));
    await tester.tap(find.text('Go'), warnIfMissed: false);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('loading shows progress, ignores taps, keeps size', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(tester, SfButton(label: 'Pay now', onPressed: () => taps++));
    final before = tester.getSize(find.byType(FilledButton));
    await pumpApp(
      tester,
      SfButton(label: 'Pay now', isLoading: true, onPressed: () => taps++),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getSize(find.byType(FilledButton)), before);
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  });

  testWidgets('leading icon is shown', (tester) async {
    await pumpApp(
      tester,
      SfButton(label: 'Add', icon: Icons.add, onPressed: () {}),
    );
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
