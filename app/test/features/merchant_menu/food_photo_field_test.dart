import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/merchant_menu/food_photo_field.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FoodPhotoField button width', () {
    for (final scale in [1.0, 2.0]) {
      for (final picked in [null, '/no/such/photo.jpg']) {
        final label = picked == null ? 'Add photo' : 'Change photo';
        testWidgets('$label matches the 160dp preview at ${scale}x', (t) async {
          await pumpApp(
            t,
            FoodPhotoField(pickedPath: picked, imageUrl: null, onTap: () {}),
            textScale: scale,
          );
          await t.pump();

          expect(find.text(label), findsOneWidget);
          final preview = find.descendant(
            of: find.byType(InkWell),
            matching: find.byType(ClipRRect),
          );
          expect(t.getSize(preview).width, 160);
          expect(t.getSize(find.byKey(const Key('food-photo-button'))).width, 160);
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
