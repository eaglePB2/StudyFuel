import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix('SfSearchBar', () => const SfSearchBar());

  testWidgets('typing reports changes and clear button resets', (tester) async {
    final values = <String>[];
    await pumpApp(tester, SfSearchBar(onChanged: values.add));
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.enterText(find.byType(TextField), 'rice');
    await tester.pump();
    expect(values, ['rice']);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expectMinTarget(tester, find.byType(IconButton));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(values.last, '');
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('submit fires', (tester) async {
    String? submitted;
    await pumpApp(tester, SfSearchBar(onSubmitted: (s) => submitted = s));
    await tester.enterText(find.byType(TextField), 'tea');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'tea');
  });

  testWidgets('read-only entry point fires onTap and is >= 48dp tall', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(tester, SfSearchBar(readOnly: true, onTap: () => taps++));
    expect(
      tester.getSize(find.byType(SearchBar)).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byType(SearchBar));
    expect(taps, 1);
  });
}
