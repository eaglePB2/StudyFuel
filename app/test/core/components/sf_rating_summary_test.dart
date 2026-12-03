import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

Widget _summary() => const SfRatingSummary(
  average: 4.4,
  count: 12,
  emptyText: 'No ratings in this period',
  delta: SfDelta(text: '+0.3 vs previous 7 days', tone: SfDeltaTone.up),
  footer: 'All time 4.3 (140)',
);

void main() {
  renderMatrix('SfRatingSummary', _summary);

  testWidgets('average, count, comparison and all time', (tester) async {
    await pumpApp(tester, _summary());
    expect(find.text('4.4 · 12 ratings'), findsOneWidget);
    expect(find.text('+0.3 vs previous 7 days'), findsOneWidget);
    expect(find.text('All time 4.3 (140)'), findsOneWidget);
  });

  testWidgets('one rating is singular', (tester) async {
    await pumpApp(
      tester,
      const SfRatingSummary(average: 5, count: 1, emptyText: 'x'),
    );
    expect(find.text('5.0 · 1 rating'), findsOneWidget);
  });

  testWidgets('no average shows the empty text and keeps the footer', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SfRatingSummary(
        average: null,
        count: 0,
        emptyText: 'No ratings in this period',
        footer: 'All time 4.3 (140)',
      ),
    );
    expect(find.text('No ratings in this period'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
    expect(find.text('All time 4.3 (140)'), findsOneWidget);
  });
}
