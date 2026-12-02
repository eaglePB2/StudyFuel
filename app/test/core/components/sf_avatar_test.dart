import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfAvatar',
    () => SfAvatar(name: 'Aina Rahman', semanticLabel: 'Photo', onTap: () {}),
  );

  test('initials: first and last word, one for a single name, ? for none', () {
    expect(SfAvatar.initials('Aina Rahman'), 'AR');
    expect(SfAvatar.initials('  nur aina binti rahman '), 'NR');
    expect(SfAvatar.initials('Aina'), 'A');
    expect(SfAvatar.initials('   '), '?');
  });

  testWidgets('without a photo it shows the initials', (tester) async {
    await pumpApp(
      tester,
      const SfAvatar(name: 'Aina Rahman', semanticLabel: 'Photo'),
    );
    expect(find.text('AR'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a photo that cannot load falls back to the initials', (tester) async {
    await pumpApp(
      tester,
      const SfAvatar(
        name: 'Aina Rahman',
        imageUrl: 'http://test/none.jpg',
        semanticLabel: 'Photo',
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('AR'), findsOneWidget);
  });

  testWidgets('with onTap: tappable, edit badge, one labelled button', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpApp(
      tester,
      SfAvatar(name: 'Aina Rahman', semanticLabel: 'Change photo', onTap: () => taps++),
    );
    expect(find.byIcon(Icons.edit), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(SfAvatar)),
      matchesSemantics(
        label: 'Change photo',
        isButton: true,
        isImage: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(SfAvatar));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('without onTap: no badge, not a button', (tester) async {
    await pumpApp(
      tester,
      const SfAvatar(name: 'Aina Rahman', semanticLabel: 'Photo'),
    );
    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('keeps its size at 200% text', (tester) async {
    await pumpApp(
      tester,
      const SfAvatar(name: 'Aina Rahman', semanticLabel: 'Photo', size: 64),
      textScale: 2.0,
    );
    expect(tester.getSize(find.byType(SfAvatar)), const Size(64, 64));
    expect(tester.takeException(), isNull);
  });
}
