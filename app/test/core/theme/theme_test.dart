import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';

void main() {
  final themes = {'light': SfTheme.light(), 'dark': SfTheme.dark()};

  for (final e in themes.entries) {
    group(e.key, () {
      final t = e.value;

      test('is Material 3 with SfColors extension', () {
        expect(t.useMaterial3, isTrue);
        expect(t.extension<SfColors>(), isNotNull);
      });

      test('Android uses the predictive back page transition', () {
        expect(
          t.pageTransitionsTheme.builders[TargetPlatform.android],
          isA<PredictiveBackPageTransitionsBuilder>(),
        );
      });

      test('text theme uses Inter', () {
        expect(t.textTheme.bodyLarge?.fontFamily, SfText.fontFamily);
        expect(t.textTheme.titleLarge?.fontFamily, SfText.fontFamily);
      });

      test('buttons are at least 48dp tall', () {
        for (final style in [
          t.filledButtonTheme.style,
          t.outlinedButtonTheme.style,
          t.textButtonTheme.style,
        ]) {
          final size = style!.minimumSize!.resolve(<WidgetState>{});
          expect(size!.height, greaterThanOrEqualTo(48));
        }
      });
    });
  }

  test('brightness matches', () {
    expect(SfTheme.light().brightness, Brightness.light);
    expect(SfTheme.dark().brightness, Brightness.dark);
  });

  test('colour extension lerps and copies', () {
    final mid = SfColors.light.lerp(SfColors.dark, 0.5);
    expect(mid.ready.bg, SfColors.light.ready.bg);
    final c = SfColors.light.copyWith(textSecondary: const Color(0xFF000000));
    expect(c.textSecondary, const Color(0xFF000000));
    expect(c.pending, SfColors.light.pending);
  });

  test('OrderStatus maps to colours', () {
    expect(OrderStatus.ready.colors(SfColors.light), SfColors.light.ready);
    expect(OrderStatus.tryParse('cancelled'), OrderStatus.cancelled);
    expect(OrderStatus.tryParse('x'), isNull);
  });

  testWidgets('context.sf resolves; Dynamic Color not used', (tester) async {
    late SfColors sf;
    await tester.pumpWidget(
      MaterialApp(
        theme: SfTheme.light(),
        home: Builder(
          builder: (context) {
            sf = context.sf;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(sf, SfColors.light);
    expect(SfTheme.light().colorScheme.primary, SfColors.light.brandBlue);
  });
}
