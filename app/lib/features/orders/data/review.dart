import 'package:studyfuel/features/browse/data/json_read.dart';

/// A visible rating with a comment, as listed on the food page.
class Review {
  const Review({
    required this.id,
    required this.stars,
    required this.comment,
    required this.reviewer,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Object? json) {
    final m = asMap(json, 'review');
    return Review(
      id: m.req<num>('id').toInt(),
      stars: m.req<int>('stars'),
      comment: m.opt<String>('comment'),
      reviewer: m.req<String>('reviewer'),
      createdAt: DateTime.parse(m.req<String>('created_at')),
      updatedAt: DateTime.parse(m.req<String>('updated_at')),
    );
  }

  final int id;
  final int stars;
  final String? comment;

  /// Server-shortened name, e.g. `Aina R.`
  final String reviewer;
  final DateTime createdAt;
  final DateTime updatedAt;
}
