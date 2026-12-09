import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_colors.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfStatusBadge',
    () => Wrap(
      children: [for (final s in OrderStatus.values) SfStatusBadge(status: s)],
    ),
  );

  for (final s in OrderStatus.values) {
    testWidgets('${s.name}: icon + label + status colours', (tester) async {
      await pumpApp(tester, SfStatusBadge(status: s));
      expect(find.text(s.label), findsOneWidget);
      expect(find.byIcon(SfStatusBadge.iconFor(s)), findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(SfStatusBadge),
          matching: find.byType(DecoratedBox),
        ),
      );
      final colors = s.colors(SfColors.light);
      expect((box.decoration as BoxDecoration).color, colors.bg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, colors.fg);
    });
  }

  testWidgets('refunded: Refunded text and the undo icon', (tester) async {
    await pumpApp(tester, const SfStatusBadge(status: OrderStatus.refunded));
    expect(find.text('Refunded'), findsOneWidget);
    expect(find.byIcon(Icons.undo), findsOneWidget);
  });

  test('every status has a distinct icon', () {
    final icons = OrderStatus.values.map(SfStatusBadge.iconFor).toSet();
    expect(icons.length, OrderStatus.values.length);
    expect(SfTheme.light(), isNotNull);
  });

  testWidgets('semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfStatusBadge(status: OrderStatus.ready));
    expect(find.bySemanticsLabel('Order status: Ready'), findsOneWidget);
    handle.dispose();
  });
}
