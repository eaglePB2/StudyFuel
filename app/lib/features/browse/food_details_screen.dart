import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_back_button.dart';
import 'package:studyfuel/features/browse/browse_error_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';
import 'package:studyfuel/features/browse/browse_not_found.dart';
import 'package:studyfuel/features/browse/data/food.dart';
import 'package:studyfuel/features/browse/food_details_body.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';
import 'package:studyfuel/features/cart/add_to_cart_bar.dart';

/// Food page. [id] is null when the link's id is not a number.
class FoodDetailsScreen extends ConsumerWidget {
  const FoodDetailsScreen({required this.id, super.key});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    // Data already on screen keeps its bar during a reload.
    final food = id == null ? null : ref.watch(foodDetailProvider(id)).value;
    return Scaffold(
      appBar: AppBar(
        leading: const BrowseBackButton(),
        title: const Text('Food'),
      ),
      body: SafeArea(
        top: false,
        child: id == null
            ? const BrowseNotFound.food()
            : BrowseAsyncView<Food>(
                value: ref.watch(foodDetailProvider(id)),
                loading: const BrowseLoading(
                  label: 'Loading food',
                  child: _FoodSkeleton(),
                ),
                error: (e) => isNotFound(e)
                    ? const BrowseNotFound.food()
                    : BrowseErrorView(
                        error: e,
                        onRetry: () => ref.invalidate(foodDetailProvider(id)),
                      ),
                data: (f) => FoodDetailsBody(food: f),
              ),
      ),
      // Not in the body, so floating snackbars sit above it.
      bottomNavigationBar: food == null ? null : AddToCartBar(food: food),
    );
  }
}

class _FoodSkeleton extends StatelessWidget {
  const _FoodSkeleton();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SfSkeleton.box(height: 180),
            SizedBox(height: SfSpacing.lg),
            SfSkeleton.line(width: 240, height: 28),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.line(width: 160),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.line(width: 100, height: 24),
            SizedBox(height: SfSpacing.lg),
            SfSkeleton.line(),
            SizedBox(height: SfSpacing.sm),
            SfSkeleton.line(),
          ],
        ),
      ),
    ),
  );
}
