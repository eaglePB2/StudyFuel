import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';
import '../../support/demo_data.dart';
import '../../support/image_fakes.dart';

void main() {
  renderMatrix(
    'SfMerchantCard',
    () => Column(
      children: [
        for (final m in DemoData.merchants)
          SfMerchantCard(name: m.name, tags: m.tags, isOpen: m.isOpen),
      ],
    ),
  );

  testWidgets('shows name, tags and open state', (tester) async {
    await pumpApp(
      tester,
      const SfMerchantCard(
        name: 'Demo Stall A',
        tags: ['Sample Rice', 'Sample Halal'],
        isOpen: true,
      ),
    );
    expect(find.text('Demo Stall A'), findsOneWidget);
    expect(find.text('Sample Rice · Sample Halal'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('closed state uses label + icon', (tester) async {
    await pumpApp(
      tester,
      const SfMerchantCard(name: 'Demo Stall A', isOpen: false),
    );
    expect(find.text('Closed'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });

  testWidgets('tap fires and target >= 48dp', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SfMerchantCard(name: 'Demo Stall A', isOpen: true, onTap: () => taps++),
    );
    expectMinTarget(tester, find.byType(InkWell));
    await tester.tap(find.text('Demo Stall A'));
    expect(taps, 1);
  });

  group('semantics', () {
    testWidgets('open: one labelled tappable node', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpApp(
        tester,
        SfMerchantCard(
          name: 'Kopi Corner',
          isOpen: true,
          tags: const ['coffee', 'breakfast'],
          onTap: () => taps++,
        ),
      );
      final node = tester.getSemantics(find.byType(SfMerchantCard));
      expect(
        node,
        matchesSemantics(
          label: 'Kopi Corner, open, coffee, breakfast',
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
      tester.semantics.tap(find.semantics.byLabel(RegExp('^Kopi Corner')));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('closed without tags or onTap', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const SfMerchantCard(name: 'Kopi Corner', isOpen: false),
      );
      expect(
        tester.getSemantics(find.byType(SfMerchantCard)),
        matchesSemantics(label: 'Kopi Corner, closed'),
      );
      handle.dispose();
    });
  });

  testWidgets('closed name is quieter than open name', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SfMerchantCard(name: 'Open Place', isOpen: true),
          SfMerchantCard(name: 'Closed Place', isOpen: false),
        ],
      ),
    );
    final open = tester.widget<Text>(find.text('Open Place')).style!.color;
    final closed = tester.widget<Text>(find.text('Closed Place')).style!.color;
    expect(closed, isNot(open));
  });

  testWidgets('2.0x text with a long name and tags does not overflow', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SfMerchantCard(
        name: DemoData.longMerchantName,
        isOpen: false,
        tags: ['Sample Drinks', 'Sample Snacks', 'Sample Dessert'],
      ),
      textScale: 2.0,
    );
    expect(tester.takeException(), isNull);
  });

  group('photo', () {
    testWidgets('shows the photo and keeps the label unchanged', (t) async {
      final handle = t.ensureSemantics();
      await pumpApp(
        t,
        const SfMerchantCard(
          name: 'Kopi Corner',
          isOpen: true,
          imageProvider: PendingImage(),
        ),
      );
      expect(find.byType(SfImagePlaceholder), findsOneWidget);
      await pumpApp(
        t,
        SfMerchantCard(name: 'Kopi Corner', isOpen: true, imageProvider: pngPhoto),
      );
      await loadPhoto(t);
      expect(find.byType(SfImagePlaceholder), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(
        t.getSemantics(find.byType(SfMerchantCard)),
        matchesSemantics(label: 'Kopi Corner, open'),
      );
      handle.dispose();
    });

    testWidgets('no url keeps the placeholder', (t) async {
      await pumpApp(t, const SfMerchantCard(name: 'Kopi Corner', isOpen: true));
      expect(find.byType(SfImagePlaceholder), findsOneWidget);
    });
  });
}
