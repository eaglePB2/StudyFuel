import 'package:studyfuel/features/browse/data/food_rating.dart';
import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';

class Food {
  const Food({
    required this.id,
    required this.name,
    required this.priceSen,
    required this.imageUrl,
    required this.available,
    required this.rating,
    required this.merchant,
    required this.description,
    required this.tags,
    required this.stock,
  });

  factory Food.fromJson(Object? json) {
    final m = asMap(json, 'food');
    return Food(
      id: m.req<num>('id').toInt(),
      name: m.req<String>('name'),
      priceSen: m.req<int>('price_sen'),
      imageUrl: m.opt<String>('image_url'),
      available: m.req<bool>('available'),
      rating: m['rating'] == null ? null : FoodRating.fromJson(m['rating']),
      merchant: MerchantSummary.fromJson(m['merchant']),
      description: blankToNull(m.opt<String>('description')),
      tags: m.list<String>('tags', (e) => e! as String),
      stock: m.req<int>('stock'),
    );
  }

  final int id;
  final String name;
  final int priceSen;
  final String? imageUrl;
  final bool available;
  final FoodRating? rating;
  final MerchantSummary merchant;
  final String? description;
  final List<String> tags;
  final int stock;
}
