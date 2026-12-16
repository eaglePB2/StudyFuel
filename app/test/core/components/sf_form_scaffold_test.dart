import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';
import '../../support/brand_finders.dart';

Widget _form({
  int fields = 2,
  bool back = false,
  bool wordmark = true,
  Widget? banner,
  String title = 'Welcome back',
}) => SfFormScaffold(
  title: title,
  subtitle: 'Sign in to order ahead.',
  showBack: back,
  showWordmark: wordmark,
  banner: banner,
  actions: [
    SfButton(label: 'Log in', fullWidth: true, onPressed: () {}),
    SfButton(
      label: 'Create account',
      variant: SfButtonVariant.outlined,
      fullWidth: true,
      onPressed: () {},
    ),
  ],
  children: [
    for (var i = 0; i < fields; i++)
      SfTextField(label: 'Field $i', labelPosition: SfLabelPosition.above),
  ],
);

void main() {
  for (final (label, mode, scale) in [
    ('light', ThemeMode.light, 1.0),
    ('dark', ThemeMode.dark, 1.0),
    ('light 2.0', ThemeMode.light, 2.0),
    ('dark 2.0', ThemeMode.dark, 2.0),
  ]) {
    testWidgets('renders without overflow ($label)', (tester) async {
      await pumpApp(
        tester,
        _form(
          fields: 3,
          banner: const SfInlineBanner(message: 'Wrong email or password.'),
        ),
        themeMode: mode,
        textScale: scale,
        scrollable: false,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows wordmark, heading, subtitle, fields and actions', (
    tester,
  ) async {
    await pumpApp(tester, _form(), scrollable: false);
    expect(brandLogo(SfBrand.studyfuel), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in to order ahead.'), findsOneWidget);
    expect(find.text('Field 0'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('wordmark and back button are optional', (tester) async {
    await pumpApp(tester, _form(wordmark: false), scrollable: false);
    expect(brandLogo(SfBrand.studyfuel), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    await pumpApp(tester, _form(back: true), scrollable: false);
    expect(find.byType(BackButton), findsOneWidget);
    expectMinTarget(tester, find.byType(BackButton));
  });

  testWidgets('heading is a header in semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _form(), scrollable: false);
    final node = tester.getSemantics(find.bySemanticsLabel('Welcome back'));
    expect(node.flagsCollection.isHeader, isTrue);
    handle.dispose();
  });

  testWidgets('actions sit at the bottom when there is room', (tester) async {
    await pumpApp(tester, _form(fields: 1), scrollable: false);
    final bottom = tester.getRect(find.text('Create account')).bottom;
    expect(bottom, lessThanOrEqualTo(800));
    expect(bottom, greaterThan(700));
  });

  testWidgets('long body: the actions scroll with it and stay reachable', (
    tester,
  ) async {
    await pumpApp(tester, _form(fields: 14), scrollable: false);
    // Actions and last field are below the fold until scrolled.
    expect(tester.getRect(find.text('Log in')).top, greaterThan(800));
    await tester.scrollUntilVisible(
      find.text('Create account'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.text('Create account'));
    expect(rect.bottom, lessThanOrEqualTo(800));
    expect(
      tester.getRect(find.text('Field 13')).bottom,
      lessThan(tester.getRect(find.text('Log in')).top),
    );
  });

  testWidgets('with the keyboard up the actions are reachable by scrolling', (
    tester,
  ) async {
    await pumpApp(tester, _form(fields: 8), scrollable: false);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Create account'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(
      tester.getRect(find.text('Create account')).bottom,
      lessThanOrEqualTo(800 - 320),
    );
  });

  testWidgets('action buttons are at least 48dp', (tester) async {
    await pumpApp(tester, _form(), scrollable: false);
    for (final label in ['Log in', 'Create account']) {
      expectMinTarget(tester, find.widgetWithText(SfButton, label));
    }
  });

  testWidgets('content is capped at the max width on wide screens', (
    tester,
  ) async {
    await pumpApp(tester, _form(), scrollable: false);
    tester.view.physicalSize = const Size(1200, 800);
    await tester.pump();
    expect(
      tester.getSize(find.byType(SfTextField).first).width,
      lessThanOrEqualTo(600),
    );
  });

  testWidgets('banner sits above the actions', (tester) async {
    await pumpApp(
      tester,
      _form(banner: const SfInlineBanner(message: 'Careful')),
      scrollable: false,
    );
    expect(
      tester.getRect(find.text('Careful')).bottom,
      lessThan(tester.getRect(find.text('Log in')).top),
    );
  });
}
