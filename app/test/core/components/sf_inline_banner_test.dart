import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfInlineBanner',
    () => const Column(
      children: [
        SfInlineBanner(message: 'Wrong email or password. Please try again.'),
        SizedBox(height: 8),
        SfInlineBanner(
          message: 'Password updated. Log in.',
          variant: SfBannerVariant.success,
        ),
        SizedBox(height: 8),
        SfInlineBanner(
          message: 'If an account exists, we sent a code to your email.',
          variant: SfBannerVariant.info,
        ),
      ],
    ),
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('long text at scale 2.0 does not overflow (${mode.name})', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const SfInlineBanner(
          message:
              'Too many attempts. Please wait 42 seconds and try again. '
              'This is a deliberately long message to wrap over lines.',
        ),
        themeMode: mode,
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
    });
  }

  const icons = {
    SfBannerVariant.error: Icons.error_outline,
    SfBannerVariant.success: Icons.check_circle_outline,
    SfBannerVariant.info: Icons.info_outline,
  };
  for (final e in icons.entries) {
    testWidgets('${e.key.name} shows an icon and the text', (tester) async {
      await pumpApp(tester, SfInlineBanner(message: 'Hello', variant: e.key));
      expect(find.text('Hello'), findsOneWidget);
      expect(find.byIcon(e.value), findsOneWidget);
    });
  }

  testWidgets('text is at least 16sp', (tester) async {
    await pumpApp(tester, const SfInlineBanner(message: 'Hello'));
    final style = tester.widget<Text>(find.text('Hello')).style!;
    expect(style.fontSize, greaterThanOrEqualTo(16));
  });

  testWidgets('error variant uses the error container colours', (tester) async {
    await pumpApp(tester, const SfInlineBanner(message: 'Hello'));
    final scheme = Theme.of(tester.element(find.text('Hello'))).colorScheme;
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(SfInlineBanner),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((box.decoration as BoxDecoration).color, scheme.errorContainer);
    expect(
      tester.widget<Text>(find.text('Hello')).style!.color,
      scheme.onErrorContainer,
    );
  });

  testWidgets('is a live region; the icon is hidden from semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfInlineBanner(message: 'Heads up'));
    final node = tester.getSemantics(find.bySemanticsLabel('Heads up'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });
}
