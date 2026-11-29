import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfRatingBadge',
    () => const SfRatingBadge(average: 4.5, count: 12),
  );

  test('format and spoken', () {
    expect(SfRatingBadge.format(4.5, 12), '4.5 (12)');
    expect(SfRatingBadge.format(4, 1), '4.0 (1)');
    expect(SfRatingBadge.format(4.26, 100), '4.3 (100)');
    expect(SfRatingBadge.spoken(4.5), 'rating 4.5 of 5');
  });

  testWidgets('shows star icon and text', (tester) async {
    await pumpApp(tester, const SfRatingBadge(average: 4.5, count: 12));
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.text('4.5 (12)'), findsOneWidget);
  });

  testWidgets('semantics reads words and pluralises', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfRatingBadge(average: 4.5, count: 12));
    expect(
      tester.getSemantics(find.byType(SfRatingBadge)),
      matchesSemantics(label: 'rating 4.5 of 5, 12 ratings'),
    );
    await pumpApp(tester, const SfRatingBadge(average: 5, count: 1));
    expect(
      tester.getSemantics(find.byType(SfRatingBadge)),
      matchesSemantics(label: 'rating 5.0 of 5, 1 rating'),
    );
    handle.dispose();
  });

  testWidgets('2.0x text in a narrow slot does not overflow', (tester) async {
    await pumpApp(
      tester,
      const SizedBox(
        width: 80,
        child: SfRatingBadge(average: 4.5, count: 12345),
      ),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });
}
