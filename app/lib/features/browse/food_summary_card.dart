import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/features/browse/data/food_summary.dart';

/// A [SfFoodCard] for a listed food; tapping opens its details. P3 never
/// shows an add button (that is P4).
class FoodSummaryCard extends StatelessWidget {
  const FoodSummaryCard({required this.food, super.key});

  final FoodSummary food;

  @override
  Widget build(BuildContext context) => SfFoodCard(
    name: food.name,
    priceSen: food.priceSen,
    merchantName: food.merchant.name,
    imageUrl: food.imageUrl,
    available: food.available,
    ratingAverage: food.rating?.average,
    ratingCount: food.rating?.count,
    onTap: () => context.push(Routes.foodDetails(food.id)),
  );
}
