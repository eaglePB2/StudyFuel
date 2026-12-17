import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/partner_theme_scope.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

/// Background of the nearest Material around [label] and the text colour on it.
(Color, Color) _read(WidgetTester t, String label) {
  final text = find.text(label);
  final bg = t
      .widgetList<Material>(
        find.ancestor(of: text, matching: find.byType(Material)),
      )
      .map((m) => m.color)
      .firstWhere((c) => c != null && c.a > 0)!;
  final fg = DefaultTextStyle.of(t.element(text)).style.color!;
  return (bg, fg);
}

Future<(Color, Color, Color, Color)> _pump(
  WidgetTester t,
  Brightness b,
  bool partner,
) async {
  await t.pumpWidget(
    MaterialApp(
      theme: b == Brightness.light ? SfTheme.light() : SfTheme.dark(),
      home: PartnerThemeScope(
        partner: partner,
        child: Scaffold(
          body: Column(
            children: [
              SfButton(
                label: 'Scan',
                variant: SfButtonVariant.tonal,
                onPressed: () {},
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Active')),
                  ButtonSegment(value: 1, label: Text('History')),
                ],
                selected: const {0},
                onSelectionChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  final (sb, sf) = _read(t, 'Scan');
  final (gb, gf) = _read(t, 'Active');
  return (sb, sf, gb, gf);
}

void main() {
  for (final b in Brightness.values) {
    final student = b == Brightness.light ? SfTheme.light() : SfTheme.dark();
    final s = student.colorScheme;

    testWidgets('student ${b.name}: tonal and selected segment unchanged', (
      t,
    ) async {
      final (sb, sf, gb, gf) = await _pump(t, b, false);
      expect([sb, gb], everyElement(s.secondaryContainer));
      expect([sf, gf], everyElement(s.onSecondaryContainer));
    });

    testWidgets('partner ${b.name}: tonal and selected segment are violet', (
      t,
    ) async {
      final (sb, sf, gb, gf) = await _pump(t, b, true);
      for (final bg in [sb, gb]) {
        expect(bg, isNot(s.secondaryContainer));
        expect(bg, isNot(s.primaryContainer));
      }
      for (final fg in [sf, gf]) {
        expect(fg, isNot(s.onSecondaryContainer));
      }
      expect(_contrast(sb, sf), greaterThanOrEqualTo(4.5));
      expect(_contrast(gb, gf), greaterThanOrEqualTo(4.5));
      // Selected segment stands out from the unselected (surface) one.
      expect(gb, isNot(s.surface));
    });
  }
}
