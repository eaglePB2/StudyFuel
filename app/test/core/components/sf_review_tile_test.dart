import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

Widget _tile({String? comment = 'Sambal was great'}) => SfReviewTile(
  stars: 4,
  foodName: 'Nasi Lemak Ayam',
  comment: comment,
  byline: 'Aina R. · 2 days ago',
);

void main() {
  renderMatrix('SfReviewTile', _tile);
  renderMatrix('SfReviewTile long comment', () => _tile(comment: 'Very ' * 80));

  testWidgets('shows food, comment and byline', (tester) async {
    await pumpApp(tester, _tile());
    expect(find.text('Nasi Lemak Ayam'), findsOneWidget);
    expect(find.text('Sambal was great'), findsOneWidget);
    expect(find.text('Aina R. · 2 days ago'), findsOneWidget);
  });

  testWidgets('no comment says so', (tester) async {
    await pumpApp(tester, _tile(comment: null));
    expect(find.text('No comment'), findsOneWidget);
  });

  testWidgets('one screen-reader node with the stars in words', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _tile());
    final label = tester.getSemantics(find.text('Nasi Lemak Ayam')).label;
    expect(label, contains('4 stars'));
    expect(label, contains('Sambal was great'));
    expect(label, contains('Aina R.'));
    handle.dispose();
  });

  testWidgets('hidden: badge, reason and dimmed comment', (tester) async {
    await pumpApp(
      tester,
      const SfReviewTile(
        stars: 1,
        foodName: 'Teh',
        comment: 'Rude',
        byline: 'x',
        hiddenReason: 'Abuse',
      ),
    );
    expect(find.text('Hidden by admin'), findsOneWidget);
    expect(find.text('Abuse'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Rude')).style?.color, isNotNull);
  });
}
