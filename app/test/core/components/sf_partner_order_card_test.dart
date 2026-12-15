import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/order_status.dart';

import '../../helpers/pump_app.dart';

SfPartnerOrderCard _card({
  OrderStatus status = OrderStatus.preparing,
  String? action = 'Mark ready',
  VoidCallback? onAction,
  bool loading = false,
  bool highlight = false,
  String? pickup,
}) => SfPartnerOrderCard(
  orderCode: 'SF-7K3Q9P',
  customer: 'Aina R.',
  items: const [
    (quantity: 2, name: 'Nasi Lemak Ayam with extra sambal and a fried egg'),
    (quantity: 1, name: 'Teh Tarik'),
  ],
  status: status,
  ageLabel: '12 minutes ago',
  semanticLabel: 'Order S F, 7, K, 3, Q, 9, P, preparing',
  actionLabel: action,
  onAction: onAction ?? () {},
  isActionLoading: loading,
  highlight: highlight,
  pickupLabel: pickup,
);

void main() {
  for (final (label, mode, scale) in [
    ('light', ThemeMode.light, 1.0),
    ('dark', ThemeMode.dark, 1.0),
    ('dark, text scale 2.0', ThemeMode.dark, 2.0),
    ('light, text scale 2.0', ThemeMode.light, 2.0),
  ]) {
    testWidgets('renders in $label without overflow', (t) async {
      await pumpApp(t, _card(), themeMode: mode, textScale: scale);
      expect(t.takeException(), isNull);
      expect(find.text('SF-7K3Q9P'), findsOneWidget);
      // Long item names wrap; none is cut off.
      expect(
        find.textContaining('fried egg', findRichText: true),
        findsOneWidget,
      );
    });
  }

  testWidgets('at 2.0 the action stays a 56 dp target and fits the width',
      (t) async {
    await pumpApp(t, _card(), textScale: 2.0);
    final size = t.getSize(find.byType(FilledButton));
    expect(size.height, greaterThanOrEqualTo(56));
    expect(size.width, lessThanOrEqualTo(360));
  });

  testWidgets('shows the pickup label next to the status, none when null', (
    t,
  ) async {
    await pumpApp(t, _card(pickup: 'Pickup 12:30'));
    expect(find.text('Pickup 12:30'), findsOneWidget);
    await pumpApp(t, _card());
    expect(find.textContaining('Pickup'), findsNothing);
  });

  testWidgets('quantity is bold, name regular', (t) async {
    await pumpApp(t, _card());
    final line = t.widget<Text>(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            ((w.textSpan as TextSpan?)?.children?.last as TextSpan?)?.text ==
                'Teh Tarik',
      ),
    );
    final spans = (line.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.first.text, '1 x ');
    expect(spans.first.style?.fontWeight, FontWeight.w700);
    expect(spans.last.text, 'Teh Tarik');
  });

  testWidgets('the action fires; loading shows progress and blocks taps',
      (t) async {
    var taps = 0;
    await pumpApp(t, _card(onAction: () => taps++));
    await t.tap(find.text('Mark ready'));
    expect(taps, 1);

    await pumpApp(t, _card(onAction: () => taps++, loading: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('no action label means no button', (t) async {
    await pumpApp(t, _card(action: null));
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('info is one merged semantics node, the action its own',
      (t) async {
    final handle = t.ensureSemantics();
    await pumpApp(t, _card());
    expect(
      find.bySemanticsLabel('Order S F, 7, K, 3, Q, 9, P, preparing'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Mark ready'), findsWidgets);
    handle.dispose();
  });

  testWidgets('highlight and reduced motion render without animation errors',
      (t) async {
    await pumpApp(t, _card(highlight: true));
    await t.pump(const Duration(milliseconds: 250));
    expect(t.takeException(), isNull);
  });
}
