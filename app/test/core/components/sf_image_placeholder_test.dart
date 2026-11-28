import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfImagePlaceholder',
    () => const SfImagePlaceholder(icon: Icons.restaurant),
  );

  testWidgets('uses requested size', (tester) async {
    await pumpApp(
      tester,
      const SfImagePlaceholder(icon: Icons.restaurant, size: 64),
    );
    expect(tester.getSize(find.byType(SfImagePlaceholder)), const Size(64, 64));
  });
}
