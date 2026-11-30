import 'package:studyfuel/features/browse/data/json_read.dart';

class FoodRating {
  const FoodRating({required this.average, required this.count});

  factory FoodRating.fromJson(Object? json) {
    final m = asMap(json, 'rating');
    return FoodRating(
      average: m.req<num>('average').toDouble(),
      count: m.req<num>('count').toInt(),
    );
  }

  final double average;
  final int count;
}
