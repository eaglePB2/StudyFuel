import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/orders/data/food_rating.dart';
import 'package:studyfuel/features/orders/order_item_rating_line.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

ItemRating _rating(int stars, String? comment) =>
    ItemRating(stars: stars, comment: comment, updatedAt: DateTime.utc(2026));

Future<ItemRating> _save(int stars, String? comment) async {
  await Future<void>.delayed(const Duration(milliseconds: 600));
  return _rating(stars, comment);
}

WidgetbookComponent orderItemRatingLineComponent() {
  return WidgetbookComponent(
    name: 'Order Item Rating Line',
    useCases: [
      WidgetbookUseCase(
        name: 'Unrated',
        builder: (context) =>
            const Stage(
              child: OrderItemRatingLine(
                itemName: 'Nasi Lemak Ayam',
                saved: null,
                onSave: _save,
              ),
            ),
      ),
      WidgetbookUseCase(
        name: 'Saved',
        builder: (context) => Stage(
          child: OrderItemRatingLine(
            itemName: 'Nasi Lemak Ayam',
            saved: _rating(4, 'Sambal was great'),
            onSave: _save,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Save Fails',
        builder: (context) => Stage(
          child: OrderItemRatingLine(
            itemName: 'Nasi Lemak Ayam',
            saved: null,
            onSave: (stars, comment) async =>
                throw const ApiNetworkException(),
          ),
        ),
      ),
    ],
  );
}
