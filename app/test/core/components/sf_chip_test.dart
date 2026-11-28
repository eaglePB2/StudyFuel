import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfChip',
    () => Wrap(
      children: [
        SfChip(
          label: 'A long filter label',
          selected: true,
          onSelected: (_) {},
        ),
        SfChip(label: 'Off', selected: false, onSelected: (_) {}),
        const SfChip.plain(label: 'Plain', icon: Icons.local_offer),
        const SfChip(label: 'Disabled', selected: false, onSelected: null),
      ],
    ),
  );

  testWidgets('selectable fires onSelected with toggled value and is >= 48dp', (
    tester,
  ) async {
    bool? v;
    await pumpApp(
      tester,
      SfChip(label: 'Halal', selected: false, onSelected: (s) => v = s),
    );
    expectMinTarget(tester, find.byType(FilterChip));
    await tester.tap(find.text('Halal'));
    expect(v, isTrue);
  });

  testWidgets('selected shows a check (not colour only)', (tester) async {
    await pumpApp(
      tester,
      SfChip(label: 'Halal', selected: true, onSelected: (_) {}),
    );
    final chip = tester.widget<FilterChip>(find.byType(FilterChip));
    expect(chip.showCheckmark, isTrue);
    expect(chip.selected, isTrue);
  });

  testWidgets('plain chip is not a FilterChip', (tester) async {
    await pumpApp(tester, const SfChip.plain(label: 'Tag'));
    expect(find.byType(FilterChip), findsNothing);
    expect(find.text('Tag'), findsOneWidget);
  });
}
