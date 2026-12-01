import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfRatingInput',
    () => Column(
      children: [
        SfRatingInput(value: 3, onChanged: (_) {}),
        const SfRatingInput(value: 4),
        SfRatingInput(value: 0, starSize: 40, onChanged: (_) {}),
      ],
    ),
  );

  testWidgets('tapping a star reports its value; targets >= 48dp', (
    tester,
  ) async {
    int? v;
    await pumpApp(tester, SfRatingInput(value: 1, onChanged: (s) => v = s));
    final targets = find.byType(InkResponse);
    expect(targets, findsNWidgets(5));
    for (final e in targets.evaluate()) {
      final size = tester.getSize(find.byWidget(e.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(targets.at(3));
    expect(v, 4);
  });

  testWidgets('read-only has no tap targets', (tester) async {
    await pumpApp(tester, const SfRatingInput(value: 2));
    expect(find.byType(InkResponse), findsNothing);
  });

  testWidgets('filled stars match value', (tester) async {
    await pumpApp(tester, const SfRatingInput(value: 3));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(5));
  });

  testWidgets('semantics: read-only summary and input star buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfRatingInput(value: 4));
    expect(find.bySemanticsLabel('Rated 4 out of 5'), findsOneWidget);
    await pumpApp(tester, SfRatingInput(value: 2, onChanged: (_) {}));
    expect(find.bySemanticsLabel('1 star'), findsOneWidget);
    expect(find.bySemanticsLabel('5 stars'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('keyboard activation selects the focused star', (tester) async {
    int? v;
    await pumpApp(tester, SfRatingInput(value: 0, onChanged: (s) => v = s));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(v, 1);
  });

  testWidgets('itemName prefixes the semantics labels', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      SfRatingInput(value: 4, itemName: 'Nasi Lemak Ayam', onChanged: (_) {}),
    );
    expect(
      find.bySemanticsLabel('Rate Nasi Lemak Ayam, 4 of 5 stars'),
      findsOneWidget,
    );
    await pumpApp(
      tester,
      const SfRatingInput(value: 4, itemName: 'Nasi Lemak Ayam'),
    );
    expect(
      find.bySemanticsLabel('Nasi Lemak Ayam: Rated 4 out of 5'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
