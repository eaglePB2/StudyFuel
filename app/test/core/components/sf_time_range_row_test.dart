import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/components/sf_field_error.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

SfTimeRangeRow _row({
  String? error,
  VoidCallback? onFrom,
  VoidCallback? onTo,
}) => SfTimeRangeRow(
  fromLabel: 'Opens',
  toLabel: 'Closes',
  from: '08:00',
  to: '17:00',
  semanticPrefix: 'Monday',
  errorText: error,
  onTapFrom: onFrom ?? () {},
  onTapTo: onTo ?? () {},
);

void main() {
  renderMatrix(
    'SfTimeRangeRow',
    () => _row(error: 'Opens must be before closes.'),
  );

  testWidgets('shows both labels and times', (t) async {
    await pumpApp(t, _row());
    expect(find.text('Opens'), findsOneWidget);
    expect(find.text('Closes'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('17:00'), findsOneWidget);
    expect(find.byType(SfFieldError), findsNothing);
  });

  testWidgets('each field fires its own callback', (t) async {
    var from = 0;
    var to = 0;
    await pumpApp(t, _row(onFrom: () => from++, onTo: () => to++));
    await t.tap(find.text('08:00'));
    await t.tap(find.text('17:00'));
    expect([from, to], [1, 1]);
  });

  testWidgets('shows the error with icon and text', (t) async {
    await pumpApp(t, _row(error: 'Opens must be before closes.'));
    expect(find.text('Opens must be before closes.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('fields are named buttons of at least 48 dp', (t) async {
    final handle = t.ensureSemantics();
    await pumpApp(t, _row());
    expect(find.bySemanticsLabel('Monday opens 08:00'), findsOneWidget);
    expect(find.bySemanticsLabel('Monday closes 17:00'), findsOneWidget);
    final inks = find.byType(InkWell);
    expect(t.getSize(inks.at(0)).height, greaterThanOrEqualTo(48));
    expect(t.getSize(inks.at(1)).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('200% text: nothing overflows', (t) async {
    await pumpApp(t, _row(error: 'Opens must be before closes.'), textScale: 2);
    expect(t.takeException(), isNull);
  });
}
