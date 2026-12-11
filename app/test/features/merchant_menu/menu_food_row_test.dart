import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/menu_food_row.dart';

import '../../support/partner_menu_harness.dart';

Future<void> _pump(WidgetTester t, PartnerFood f, {double dpr = 1}) async {
  t.view.devicePixelRatio = dpr;
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(
      theme: SfTheme.light(),
      home: Scaffold(
        body: MenuFoodRow(
          food: f,
          busy: false,
          onToggle: () {},
          onEdit: () {},
          onQuickStock: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('an admin-hidden active food is announced once, as hidden', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(t, food(hiddenReason: 'Bad photo'));
    final label = t.getSemantics(find.byKey(const Key('food-row-1'))).label;
    expect(label, contains('hidden by admin'));
    expect(label, isNot(contains('menu')));
    handle.dispose();
  });

  testWidgets('a plain food is announced as on or off the menu', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, food());
    expect(
      t.getSemantics(find.byKey(const Key('food-row-1'))).label,
      endsWith('on the menu'),
    );
    await _pump(t, food(active: false));
    expect(
      t.getSemantics(find.byKey(const Key('food-row-1'))).label,
      endsWith('off the menu'),
    );
    handle.dispose();
  });

  testWidgets('the thumbnail is decoded at thumbnail size x pixel ratio', (
    t,
  ) async {
    await _pump(t, food(imageUrl: 'http://x/a.jpg'), dpr: 3);
    final image = t.widget<Image>(find.byType(Image));
    final p = image.image as ResizeImage;
    expect(p.width, 168);
    expect(p.height, 168);
  });
}
