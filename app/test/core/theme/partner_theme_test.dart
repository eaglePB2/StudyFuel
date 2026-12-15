import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/partner_theme_scope.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';
import 'package:studyfuel/core/tokens/sf_palette.dart';

void main() {
  final pairs = {
    'light': (SfTheme.light(), SfTheme.partnerLight()),
    'dark': (SfTheme.dark(), SfTheme.partnerDark()),
  };

  for (final e in pairs.entries) {
    final (student, partner) = e.value;
    final sfStudent = student.extension<SfColors>()!;
    final sfPartner = partner.extension<SfColors>()!;

    group('PartnerFuel ${e.key}', () {
      test(
        'every order status has the same colours for students and partners',
        () {
          for (final st in OrderStatus.values) {
            expect(
              st.colors(sfPartner),
              st.colors(sfStudent),
              reason: '${st.name} must not change per role',
            );
          }
        },
      );

      test('error colours are shared', () {
        expect(partner.colorScheme.error, student.colorScheme.error);
        expect(partner.colorScheme.onError, student.colorScheme.onError);
        expect(sfPartner.cancelled, sfStudent.cancelled);
      });

      test('only the accent and the primary family differ', () {
        expect(sfPartner.accent, isNot(sfStudent.accent));
        expect(partner.colorScheme.primary, sfPartner.accent);
        expect(partner.colorScheme.primary, isNot(student.colorScheme.primary));
        expect(sfPartner.brandGreen, sfStudent.brandGreen);
        expect(sfPartner.brandGrey, sfStudent.brandGrey);
        expect(sfPartner.textSecondary, sfStudent.textSecondary);
        expect(partner.colorScheme.surface, student.colorScheme.surface);
        expect(partner.colorScheme.tertiary, student.colorScheme.tertiary);
      });

      test('coral never reaches the UI', () {
        const coral = Color(0xFFFF5757);
        expect(partner.colorScheme.primary, isNot(coral));
        expect(partner.colorScheme.error, isNot(coral));
      });
    });
  }

  test('logo violet is not the UI accent (4.41:1 with white text)', () {
    expect(SfPalette.partnerAccent, isNot(const Color(0xFF8C52FF)));
  });

  testWidgets('scope swaps the accent for partners only', (tester) async {
    Future<void> check(bool partner, Brightness b, SfColors want) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: b == Brightness.light ? SfTheme.light() : SfTheme.dark(),
          home: PartnerThemeScope(
            partner: partner,
            child: const SizedBox(key: Key('probe')),
          ),
        ),
      );
      await tester.pumpAndSettle(); // MaterialApp animates theme changes
      final sf = tester.element(find.byKey(const Key('probe'))).sf;
      expect(sf.accent, want.accent, reason: 'partner=$partner $b');
    }

    await check(true, Brightness.light, SfColors.partnerLight);
    await check(true, Brightness.dark, SfColors.partnerDark);
    await check(false, Brightness.light, SfColors.light);
    await check(false, Brightness.dark, SfColors.dark);
  });
}
