import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfInfoRow',
    () => const SfInfoRow(
      icon: Icons.phone_outlined,
      label: 'Phone',
      value: '+60312345678',
    ),
  );

  testWidgets('shows label and a selectable value', (tester) async {
    await pumpApp(
      tester,
      const SfInfoRow(
        icon: Icons.phone_outlined,
        label: 'Phone',
        value: '+60312345678',
      ),
    );
    expect(find.text('Phone'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('+60312345678'), findsOneWidget);
    expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
  });

  testWidgets('has no tap action (no call or mail launching in P3)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SfInfoRow(
        icon: Icons.email_outlined,
        label: 'Email',
        value: 'kopi@example.test',
      ),
    );
    final node = tester.getSemantics(find.byType(SfInfoRow));
    expect(node.label, 'Email: kopi@example.test');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('one semantics node whose label has both label and value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SfInfoRow(
        icon: Icons.phone_outlined,
        label: 'Phone',
        value: '+60312345678',
      ),
    );
    final node = tester.getSemantics(find.byType(SfInfoRow));
    expect(node.label, contains('Phone'));
    expect(node.label, contains('+60312345678'));
    expect(node.label, 'Phone: +60312345678');
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('a long address wraps at 2.0x without overflow', (tester) async {
    await pumpApp(
      tester,
      const SfInfoRow(
        icon: Icons.place_outlined,
        label: 'Address',
        value:
            'Block B, ground floor, Faculty of Computing, '
            'University Campus, 12345 Example City',
      ),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });
}
