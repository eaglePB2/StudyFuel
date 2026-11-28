import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfTextField',
    () => const Column(
      children: [
        SfTextField(
          label: 'Email',
          helperText: 'Use your university email address please',
          prefixIcon: Icons.mail,
        ),
        SfTextField(
          label: 'Password',
          obscureToggle: true,
          errorText: 'Password must be at least 8 characters long',
          labelPosition: SfLabelPosition.above,
        ),
      ],
    ),
  );

  testWidgets('inside label, helper and error text', (tester) async {
    await pumpApp(
      tester,
      const SfTextField(label: 'Email', helperText: 'Help'),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Help'), findsOneWidget);
    await pumpApp(
      tester,
      const SfTextField(label: 'Email', helperText: 'Help', errorText: 'Bad'),
    );
    expect(find.text('Bad'), findsOneWidget);
  });

  testWidgets('above label renders outside the field decoration', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SfTextField(label: 'Name', labelPosition: SfLabelPosition.above),
    );
    expect(find.text('Name'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('onChanged fires', (tester) async {
    String? v;
    await pumpApp(tester, SfTextField(label: 'X', onChanged: (s) => v = s));
    await tester.enterText(find.byType(TextField), 'hello');
    expect(v, 'hello');
  });

  testWidgets('obscure toggle hides/shows text; toggle is >= 48dp', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SfTextField(label: 'Password', obscureToggle: true),
    );
    bool obscured() =>
        tester.widget<TextField>(find.byType(TextField)).obscureText;
    expect(obscured(), isTrue);
    expectMinTarget(tester, find.byType(IconButton));
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(obscured(), isFalse);
  });

  testWidgets('prefix and suffix are shown', (tester) async {
    await pumpApp(
      tester,
      const SfTextField(
        label: 'X',
        prefixIcon: Icons.person,
        suffix: Icon(Icons.info),
      ),
    );
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.info), findsOneWidget);
  });

  testWidgets('above-label is the accessible name of the field', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      const SfTextField(label: 'Email', labelPosition: SfLabelPosition.above),
    );
    final node = tester.getSemantics(find.byType(TextField));
    expect(node.label, contains('Email'));
    expect(find.bySemanticsLabel('Email'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('error shows an icon and text of at least 14sp', (tester) async {
    await pumpApp(tester, const SfTextField(label: 'Email', errorText: 'Bad'));
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final style = tester.widget<Text>(find.text('Bad')).style!;
    expect(style.fontSize, greaterThanOrEqualTo(14));
  });

  testWidgets('error text is announced as a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfTextField(label: 'Email', errorText: 'Bad'));
    final node = tester.getSemantics(find.text('Bad'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });
}
