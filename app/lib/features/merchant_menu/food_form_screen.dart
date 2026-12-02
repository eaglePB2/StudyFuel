import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/merchant_menu/food_form.dart';
import 'package:studyfuel/features/merchant_menu/partner_menu_messages.dart';
import 'package:studyfuel/features/merchant_menu/providers/partner_menu_providers.dart';

/// Add ([FoodFormScreen.new]) or edit ([FoodFormScreen.edit]) a food. Edit
/// loads the food first; a bad or deleted id shows "no longer exists".
class FoodFormScreen extends ConsumerWidget {
  const FoodFormScreen({super.key}) : id = null, isEdit = false;

  /// [id] null (a malformed route id) shows the not-found state.
  const FoodFormScreen.edit({required this.id, super.key}) : isEdit = true;

  final int? id;
  final bool isEdit;

  Widget _page(Widget body) => Scaffold(
    appBar: AppBar(title: const Text('Edit food')),
    body: body,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isEdit) return const FoodForm();
    final id = this.id;
    if (id == null) {
      return _page(
        const SfErrorState(
          title: 'Food not found',
          message: PartnerMenuMessages.foodGone,
        ),
      );
    }
    return ref
        .watch(partnerFoodProvider(id))
        .when(
          data: (food) => FoodForm(food: food),
          loading: () => _page(
            const BrowseLoading(
              label: 'Loading food',
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (e, _) {
            final api = ApiException.of(e);
            return _page(
              SfErrorState(
                message: PartnerMenuMessages.messageFor(api),
                onRetry: api.code == 'not_found'
                    ? null
                    : () => ref.invalidate(partnerFoodProvider(id)),
              ),
            );
          },
        );
  }
}
