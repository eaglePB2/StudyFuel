import 'package:studyfuel/features/browse/data/food_merchant_ref.dart';
import 'package:studyfuel/features/browse/data/food_rating.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';

class FoodSummary {
  const FoodSummary({
    required this.id,
    required this.name,
    required this.priceSen,
    required this.imageUrl,
    required this.available,
    required this.rating,
    required this.merchant,
  });

  factory FoodSummary.fromJson(Object? json) {
    final m = asMap(json, 'food');
    return FoodSummary(
      id: m.req<num>('id').toInt(),
      name: m.req<String>('name'),
      priceSen: m.req<int>('price_sen'),
      imageUrl: m.opt<String>('image_url'),
      available: m.req<bool>('available'),
      rating: m['rating'] == null ? null : FoodRating.fromJson(m['rating']),
      merchant: FoodMerchantRef.fromJson(m['merchant']),
    );
  }

  final int id;
  final String name;

  /// Integer sen (MYR). The app formats it.
  final int priceSen;
  final String? imageUrl;
  final bool available;

  /// Null when nobody has rated it yet.
  final FoodRating? rating;
  final FoodMerchantRef merchant;
}
