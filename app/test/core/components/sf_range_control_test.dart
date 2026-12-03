import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

Widget _control({int selected = 0, ValueChanged<int>? onChanged}) =>
    SfRangeControl(
      labels: const ['Today', '7 days', '30 days'],
      selected: selected,
      onChanged: onChanged ?? (_) {},
    );

void main() {
  renderMatrix('SfRangeControl', _control);

  testWidgets('reports the tapped index', (tester) async {
    int? picked;
    await pumpApp(tester, _control(onChanged: (i) => picked = i));
    await tester.tap(find.text('30 days'));
    expect(picked, 2);
  });

  testWidgets('shows the selected segment', (tester) async {
    await pumpApp(tester, _control(selected: 1));
    final b = tester.widget<SegmentedButton<int>>(
      find.byType(SegmentedButton<int>),
    );
    expect(b.selected, {1});
  });

  testWidgets('segments are at least 48dp tall, also at 1.3x text', (
    tester,
  ) async {
    await pumpApp(tester, _control(), textScale: 1.3);
    expect(
      tester.getSize(find.byType(SegmentedButton<int>)).height,
      greaterThanOrEqualTo(48),
    );
    expect(tester.takeException(), isNull);
  });
}
