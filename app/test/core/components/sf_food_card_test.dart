import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';
import '../../support/demo_data.dart';
import '../../support/image_fakes.dart';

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

  group('sold out and rating', () {
    testWidgets('sold out shows a Sold out label and a muted price', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Sample Chicken Rice',
          priceSen: 650,
          merchantName: 'Demo Stall A',
          available: false,
        ),
      );
      expect(find.text('Sold out'), findsOneWidget);
      final price = tester.widget<Text>(find.text('RM 6.50'));
      final theme = Theme.of(tester.element(find.text('RM 6.50')));
      expect(price.style!.color, isNot(theme.colorScheme.onSurface));
    });

    testWidgets('available shows no sold out label', (tester) async {
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Sample Chicken Rice',
          priceSen: 650,
          merchantName: 'Demo Stall A',
        ),
      );
      expect(find.text('Sold out'), findsNothing);
    });

    testWidgets('rating shows only when given', (tester) async {
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Sample Chicken Rice',
          priceSen: 650,
          merchantName: 'Demo Stall A',
          ratingAverage: 4.5,
          ratingCount: 12,
        ),
      );
      expect(find.text('4.5 (12)'), findsOneWidget);
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Sample Chicken Rice',
          priceSen: 650,
          merchantName: 'Demo Stall A',
        ),
      );
      expect(find.byType(SfRatingBadge), findsNothing);
    });

    testWidgets('long name, rating and sold out fit at 2.0x', (tester) async {
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Sample Extra Large Iced Tea with Lemon and Honey Deluxe',
          priceSen: 1250,
          originalPriceSen: 1500,
          merchantName: DemoData.longMerchantName,
          tag: 'Sample Cold',
          available: false,
          ratingAverage: 4.5,
          ratingCount: 12,
        ),
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('semantics', () {
    testWidgets('one labelled tappable node with rating and sold out', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpApp(
        tester,
        SfFoodCard(
          name: 'Nasi Lemak',
          priceSen: 850,
          merchantName: 'Kopi Corner',
          available: false,
          ratingAverage: 4.5,
          ratingCount: 12,
          onTap: () => taps++,
        ),
      );
      final node = tester.getSemantics(find.byType(SfFoodCard));
      expect(
        node,
        matchesSemantics(
          label: 'Nasi Lemak, RM 8.50, Kopi Corner, rating 4.5 of 5, sold out',
          isButton: true,
          hasTapAction: true,
        ),
      );
      var children = 0;
      node.visitChildren((_) {
        children++;
        return true;
      });
      expect(children, 0);
      tester.semantics.tap(find.semantics.byLabel(RegExp('^Nasi Lemak')));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('without rating or onTap the label is plain text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const SfFoodCard(
          name: 'Nasi Lemak',
          priceSen: 850,
          merchantName: 'Kopi Corner',
        ),
      );
      expect(
        tester.getSemantics(find.byType(SfFoodCard)),
        matchesSemantics(label: 'Nasi Lemak, RM 8.50, Kopi Corner'),
      );
      handle.dispose();
    });

    testWidgets('with an add button the button stays its own node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var adds = 0;
      await pumpApp(
        tester,
        SfFoodCard(
          name: 'Nasi Lemak',
          priceSen: 850,
          merchantName: 'Kopi Corner',
          onTap: () {},
          onAdd: () => adds++,
        ),
      );
      final node = tester.getSemantics(find.byType(IconButton));
      expect(node.tooltip, 'Add Nasi Lemak to cart');
      await tester.tap(find.byType(IconButton));
      expect(adds, 1);
      handle.dispose();
    });
  });

  group('photo', () {
    SfFoodCard card({ImageProvider? provider}) => SfFoodCard(
      name: 'Nasi Lemak',
      priceSen: 850,
      merchantName: 'Kopi Corner',
      imageProvider: provider,
    );

    testWidgets('shows the photo and keeps the label unchanged', (t) async {
      final handle = t.ensureSemantics();
      await pumpApp(t, card(provider: const PendingImage()));
      expect(find.byType(SfImagePlaceholder), findsOneWidget);
      await pumpApp(t, card(provider: pngPhoto));
      await loadPhoto(t);
      expect(find.byType(SfImagePlaceholder), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(
        t.getSemantics(find.byType(SfFoodCard)),
        matchesSemantics(label: 'Nasi Lemak, RM 8.50, Kopi Corner'),
      );
      handle.dispose();
    });

    testWidgets('no url keeps the placeholder', (t) async {
      await pumpApp(t, card());
      expect(find.byType(SfImagePlaceholder), findsOneWidget);
    });
  });
}
