import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfSectionHeader',
    () => const SfSectionHeader(title: 'Our partners'),
  );

  testWidgets('shows the title as a header node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfSectionHeader(title: 'Our partners'));
    expect(find.text('Our partners'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Our partners')),
      matchesSemantics(label: 'Our partners', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('a long title wraps at 2.0x', (tester) async {
    await pumpApp(
      tester,
      const SfSectionHeader(title: 'A deliberately long section heading here'),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });
}
