import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix('SfQrPanel', () => const SfQrPanel(data: 'DEMO-1042'));

  testWidgets('is square, capped at maxSize, white regardless of theme', (
    tester,
  ) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pumpApp(
        tester,
        const SfQrPanel(data: 'DEMO-1042', maxSize: 200),
        themeMode: mode,
      );
      final size = tester.getSize(find.byType(AspectRatio));
      expect(size.width, size.height);
      expect(size.width, lessThanOrEqualTo(200));
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(SfQrPanel),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).color, Colors.white);
    }
  });

  testWidgets('fills available width up to default max', (tester) async {
    await pumpApp(tester, const SfQrPanel(data: 'x'));
    // 328 available, capped at the 320 default max.
    expect(tester.getSize(find.byType(AspectRatio)).width, 320);
  });

  testWidgets('renders a real QR and clamps size above 320', (tester) async {
    await pumpApp(tester, const SfQrPanel(data: 'x', maxSize: 900));
    expect(find.byType(QrImageView), findsOneWidget);
    expect(tester.getSize(find.byType(AspectRatio)).width, lessThanOrEqualTo(320));
  });

  testWidgets('semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfQrPanel(data: 'x'));
    expect(find.bySemanticsLabel('Pickup QR code'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('different data repaints', (tester) async {
    await pumpApp(tester, const SfQrPanel(data: 'a'));
    await pumpApp(tester, const SfQrPanel(data: 'b'));
    expect(tester.takeException(), isNull);
  });
}
