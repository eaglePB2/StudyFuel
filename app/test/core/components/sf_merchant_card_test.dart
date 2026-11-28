import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/demo/demo_data.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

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
}
