import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows its child under the content with a top divider', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          Expanded(child: Text('content')),
          SfBottomActionBar(child: Text('action')),
        ],
      ),
      scrollable: false,
    );
    expect(find.text('action'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('action')).dy,
      greaterThan(tester.getTopLeft(find.text('content')).dy),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(SfBottomActionBar),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((box.decoration as BoxDecoration).border, isNotNull);
  });

  testWidgets('keeps a 48dp button reachable at 2.0x text', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          const Expanded(child: Text('content')),
          SfBottomActionBar(
            child: SfButton(
              label: 'Pay with PayPal · RM 17.00',
              fullWidth: true,
              onPressed: () {},
            ),
          ),
        ],
      ),
      scrollable: false,
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SfButton), findsOneWidget);
  });
}
