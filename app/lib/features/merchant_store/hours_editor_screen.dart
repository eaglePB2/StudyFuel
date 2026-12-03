import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/merchant_store/hours_editor.dart';
import 'package:studyfuel/features/merchant_store/partner_store_messages.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

/// Opening hours editor, pushed over the shell. Waits for the shared store
/// when it has not loaded yet.
class HoursEditorScreen extends ConsumerWidget {
  const HoursEditorScreen({super.key});

  Widget _page(Widget body) => Scaffold(
    appBar: AppBar(title: const Text('Opening hours')),
    body: body,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(partnerStoreProvider);
    final store = s.store;
    if (store != null) return HoursEditor(store: store);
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
        label: 'Loading hours',
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
