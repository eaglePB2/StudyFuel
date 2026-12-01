import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/orders/data/review.dart';
import 'package:studyfuel/features/orders/review_tile.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

final _now = DateTime.utc(2026, 12, 3, 12);

Review _review({int stars = 5, String? comment = 'Crispy and hot'}) => Review(
  id: 1,
  stars: stars,
  comment: comment,
  reviewer: 'Aina R.',
  createdAt: _now.subtract(const Duration(days: 2)),
  updatedAt: _now.subtract(const Duration(days: 2)),
);

WidgetbookComponent reviewTileComponent() {
  return WidgetbookComponent(
    name: 'Review Tile',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) =>
            Stage(child: ReviewTile(review: _review(), now: _now)),
      ),
      WidgetbookUseCase(
        name: 'Long Comment',
        builder: (context) => Stage(
          child: ReviewTile(
            review: _review(
              stars: 3,
              comment: List.filled(12, 'Portion was big and tasty.').join(' '),
            ),
            now: _now,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Review List',
        builder: (context) => Stage(
          scroll: true,
          center: false,
          child: Column(
            children: [
              for (final s in [5, 4, 2])
                ReviewTile(review: _review(stars: s), now: _now),
            ],
          ),
        ),
      ),
    ],
  );
}
