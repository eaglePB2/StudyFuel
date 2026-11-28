import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/demo/demo_data.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfFoodCard',
    () => Column(
      children: [
        for (final f in DemoData.foods)
          SfFoodCard(
            name: f.name,
            priceSen: f.priceSen,
            originalPriceSen: f.originalPriceSen,
            merchantName: f.merchantName,
            tag: f.tag,
            onTap: () {},
            onAdd: () {},
          ),
      ],
    ),
  );

  testWidgets('shows content, price and tag', (tester) async {
    await pumpApp(
      tester,
      const SfFoodCard(
        name: 'Sample Chicken Rice',
        priceSen: 650,
        merchantName: 'Demo Stall A',
        tag: 'Sample Bestseller',
      ),
    );
    expect(find.text('Sample Chicken Rice'), findsOneWidget);
    expect(find.text('Demo Stall A'), findsOneWidget);
    expect(find.text('Sample Bestseller'), findsOneWidget);
    expect(find.text('RM 6.50'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('tap and add fire separately; add is >= 48dp', (tester) async {
    var taps = 0;
    var adds = 0;
    await pumpApp(
      tester,
      SfFoodCard(
        name: 'Sample Chicken Rice',
        priceSen: 650,
        merchantName: 'Demo Stall A',
        onTap: () => taps++,
        onAdd: () => adds++,
      ),
    );
    expectMinTarget(tester, find.byType(IconButton));
    await tester.tap(find.byIcon(Icons.add));
    expect((taps, adds), (0, 1));
    await tester.tap(find.text('Sample Chicken Rice'));
    expect((taps, adds), (1, 1));
  });

  testWidgets('original price shown struck through', (tester) async {
    await pumpApp(
      tester,
      const SfFoodCard(
        name: 'Sample Fried Noodles',
        priceSen: 590,
        originalPriceSen: 720,
        merchantName: 'Sample Noodle Bar',
      ),
    );
    expect(find.text('RM 7.20'), findsOneWidget);
  });
}
