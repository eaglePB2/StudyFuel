import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfStatusPill',
    () => const Wrap(
      children: [
        SfStatusPill.open(),
        SfStatusPill.closed(),
        SfStatusPill.soldOut(),
      ],
    ),
  );

  testWidgets('open: text and icon', (tester) async {
    await pumpApp(tester, const SfStatusPill.open());
    expect(find.text('Open'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('closed: text and icon, not colour alone', (tester) async {
    await pumpApp(tester, const SfStatusPill.closed());
    expect(find.text('Closed'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });

  testWidgets('sold out: text and icon', (tester) async {
    await pumpApp(tester, const SfStatusPill.soldOut());
    expect(find.text('Sold out'), findsOneWidget);
    expect(find.byIcon(Icons.block), findsOneWidget);
  });

  testWidgets('paused: warning tone, icon and text, with the time', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Column(
        children: [
          SfStatusPill.paused(),
          SfStatusPill.paused(backAt: '14:30'),
        ],
      ),
    );
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Paused · back at 14:30'), findsOneWidget);
    expect(find.byIcon(Icons.pause_circle), findsNWidgets(2));
    expect(
      tester.widget<SfStatusPill>(find.byType(SfStatusPill).first).tone,
      SfStatusPillTone.warning,
    );
  });

  testWidgets('ofOpen picks the state', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          SfStatusPill.ofOpen(isOpen: true),
          SfStatusPill.ofOpen(isOpen: false),
        ],
      ),
    );
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
  });

  testWidgets('positive and neutral tones use different fills', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SfStatusPill.open(key: ValueKey('o')),
          SfStatusPill.closed(key: ValueKey('c')),
        ],
      ),
    );
    Color fill(String k) =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byKey(ValueKey(k)),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color!;
    expect(fill('o'), isNot(fill('c')));
  });

  testWidgets('is one labelled semantics node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfStatusPill.soldOut());
    expect(
      tester.getSemantics(find.byType(SfStatusPill)),
      matchesSemantics(label: 'Sold out'),
    );
    handle.dispose();
  });

  testWidgets('survives 2.0x text in a narrow slot', (tester) async {
    await pumpApp(
      tester,
      const SizedBox(width: 90, child: SfStatusPill.soldOut()),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });
}
