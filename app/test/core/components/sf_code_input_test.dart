import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

Finder get _field => find.descendant(
  of: find.byType(SfCodeInput),
  matching: find.byType(TextField),
);

void main() {
  renderMatrix(
    'SfCodeInput',
    () => const Column(
      children: [
        SfCodeInput(),
        SizedBox(height: 16),
        SfCodeInput(
          errorText: 'That code is not right. Check it and try again.',
        ),
        SizedBox(height: 16),
        SfCodeInput(enabled: false),
      ],
    ),
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('text scale 2.0 does not overflow (${mode.name})', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const SfCodeInput(
          errorText: 'Too many wrong codes. Request a new code and try again.',
        ),
        themeMode: mode,
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cells and the whole input are at least 48dp', (tester) async {
    await pumpApp(tester, const SfCodeInput());
    expectMinTarget(tester, find.byType(SfCodeInput));
    final cells = find.descendant(
      of: find.byType(SfCodeInput),
      matching: find.byType(DecoratedBox),
    );
    expect(cells, findsNWidgets(6));
    for (var i = 0; i < 6; i++) {
      expectMinTarget(tester, cells.at(i));
    }
  });

  testWidgets('digits show in the cells', (tester) async {
    await pumpApp(tester, const SfCodeInput());
    await tester.enterText(_field, '123');
    await tester.pump();
    for (final d in ['1', '2', '3']) {
      expect(find.text(d), findsOneWidget);
    }
  });

  testWidgets('keeps only digits and at most the length (paste)', (
    tester,
  ) async {
    final seen = <String>[];
    await pumpApp(tester, SfCodeInput(onChanged: seen.add));
    await tester.enterText(_field, '12 ab-34');
    await tester.pump();
    expect(tester.widget<TextField>(_field).controller!.text, '1234');
    await tester.enterText(_field, '9876543210');
    await tester.pump();
    expect(tester.widget<TextField>(_field).controller!.text, '987654');
    expect(seen.last, '987654');
  });

  testWidgets('onCompleted fires once, only on the last digit', (tester) async {
    final done = <String>[];
    await pumpApp(tester, SfCodeInput(onCompleted: done.add));
    await tester.enterText(_field, '12345');
    await tester.pump();
    expect(done, isEmpty);
    await tester.enterText(_field, '123456');
    await tester.pump();
    expect(done, ['123456']);
  });

  testWidgets('is a numeric one-time-code field', (tester) async {
    await pumpApp(tester, const SfCodeInput());
    final f = tester.widget<TextField>(_field);
    expect(f.keyboardType, TextInputType.number);
    expect(f.autofillHints, contains(AutofillHints.oneTimeCode));
  });

  testWidgets('tapping the cells focuses the field', (tester) async {
    await pumpApp(tester, const SfCodeInput());
    expect(
      tester.widget<TextField>(_field).focusNode?.hasFocus ?? false,
      false,
    );
    await tester.tap(find.byType(SfCodeInput));
    await tester.pump();
    expect(tester.widget<TextField>(_field).focusNode!.hasFocus, isTrue);
  });

  testWidgets('error text has an icon and text', (tester) async {
    await pumpApp(tester, const SfCodeInput(errorText: 'Wrong code'));
    expect(find.text('Wrong code'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('without error text there is no message', (tester) async {
    await pumpApp(tester, const SfCodeInput(isError: true));
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('disabled ignores input', (tester) async {
    await pumpApp(tester, const SfCodeInput(enabled: false));
    expect(tester.widget<TextField>(_field).enabled, isFalse);
  });

  testWidgets('semantics: one labelled field with the digit count', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfCodeInput());
    expect(
      find.bySemanticsLabel('Verification code, 0 of 6 digits'),
      findsOneWidget,
    );
    await tester.enterText(_field, '123');
    await tester.pump();
    final node = tester.getSemantics(
      find.bySemanticsLabel('Verification code, 3 of 6 digits'),
    );
    expect(node.flagsCollection.isTextField, isTrue);
    // Cells are hidden from the accessibility tree: no stray digit nodes.
    expect(find.bySemanticsLabel('1'), findsNothing);
    handle.dispose();
  });

  testWidgets('semantics: exposes tap, focus and setText; setText fills', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final done = <String>[];
    await pumpApp(tester, SfCodeInput(onCompleted: done.add));
    final node = tester.getSemantics(
      find.bySemanticsLabel('Verification code, 0 of 6 digits'),
    );
    expect(node.flagsCollection.isTextField, isTrue);
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
    // Flutter offers setText only once the field has focus (as TalkBack
    // does: focus/tap first, then edit).
    tester.semantics.performAction(
      find.semantics.byLabel('Verification code, 0 of 6 digits'),
      SemanticsAction.focus,
    );
    await tester.pump();
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Verification code, 0 of 6 digits'))
          .getSemanticsData()
          .hasAction(SemanticsAction.setText),
      isTrue,
    );
    // Named once: the label is not repeated on a second node.
    expect(
      find.bySemanticsLabel(RegExp('Verification code')),
      findsOneWidget,
    );

    tester.semantics.performAction(
      find.semantics.byLabel('Verification code, 0 of 6 digits'),
      SemanticsAction.setText,
      args: '123456',
    );
    await tester.pump();
    expect(tester.widget<TextField>(_field).controller!.text, '123456');
    expect(done, ['123456']);
    handle.dispose();
  });

  testWidgets('custom semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfCodeInput(semanticLabel: 'Code from email'));
    expect(
      find.bySemanticsLabel('Code from email, 0 of 6 digits'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
