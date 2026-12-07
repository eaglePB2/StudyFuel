import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix('SfHiddenByAdminBadge', () => const SfHiddenByAdminBadge());

  testWidgets('text and icon, not colour alone', (tester) async {
    await pumpApp(tester, const SfHiddenByAdminBadge());
    expect(find.text('Hidden by admin'), findsOneWidget);
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
  });
}
