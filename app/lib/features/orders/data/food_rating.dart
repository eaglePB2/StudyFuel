import 'package:studyfuel/features/browse/data/json_read.dart';

/// The student's own rating of one order line.
/// (Not browse's `FoodRating`, which is a food's average.)
class ItemRating {
  const ItemRating({
    required this.stars,
    required this.comment,
    required this.updatedAt,
  });

  factory ItemRating.fromJson(Object? json) {
    final m = asMap(json, 'rating');
    return ItemRating(
      stars: m.req<int>('stars'),
      comment: m.opt<String>('comment'),
      updatedAt: DateTime.parse(m.req<String>('updated_at')),
    );
  }

  final int stars;
  final String? comment;
  final DateTime updatedAt;
}
