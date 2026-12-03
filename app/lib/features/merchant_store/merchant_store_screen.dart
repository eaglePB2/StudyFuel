import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/merchant_store/partner_store_messages.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';
import 'package:studyfuel/features/merchant_store/store_form.dart';

/// Stall Store tab: pause control, shop photo, profile fields and opening
/// hours. Waits for the shared store, which the Orders chip loads as well.
class MerchantStoreScreen extends ConsumerWidget {
  const MerchantStoreScreen({super.key});

  Widget _page(Widget body) => Scaffold(
    appBar: AppBar(title: const Text('Store')),
    body: body,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(partnerStoreProvider);
    final store = s.store;
    if (store != null) return StoreForm(initial: store);
    final error = s.error;
    if (error != null) {
      return _page(
        SfErrorState(
          message: PartnerStoreMessages.messageFor(error),
          onRetry: ref.read(partnerStoreProvider.notifier).refresh,
        ),
      );
    }
    return _page(
      const BrowseLoading(
        label: 'Loading store',
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
