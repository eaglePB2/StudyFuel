import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfReviewTileComponent() {
  return WidgetbookComponent(
    name: 'Sf Review Tile',
    useCases: [
      WidgetbookUseCase(
        name: 'With Comment',
        builder: (context) => const Stage(
          child: SfReviewTile(
            stars: 5,
            foodName: 'Nasi Lemak Ayam',
            comment: 'Sambal was great',
            byline: 'Aina R. · 2 days ago',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Comment',
        builder: (context) => const Stage(
          child: SfReviewTile(
            stars: 3,
            foodName: 'Teh Tarik',
            byline: 'Daniel T. · 1 hour ago',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Hidden By Admin',
        builder: (context) => const Stage(
          child: SfReviewTile(
            stars: 1,
            foodName: 'Nasi Lemak Ayam',
            comment: 'Rude comment',
            byline: 'Aina R. · 2 days ago',
            hiddenReason: 'Abusive language',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Long Comment',
        builder: (context) => Stage(
          scroll: true,
          child: SfReviewTile(
            stars: 4,
            foodName: 'Nasi Lemak Ayam with extra sambal and fried egg',
            comment: 'Really good, and ready right on time. ' * 6,
            byline: 'Siti N. · 3 weeks ago',
          ),
        ),
      ),
    ],
  );
}
