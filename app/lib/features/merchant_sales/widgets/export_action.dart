import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/features/merchant_sales/data/sales_range.dart';
import 'package:studyfuel/features/merchant_sales/partner_sales_messages.dart';
import 'package:studyfuel/features/merchant_sales/providers/sales_providers.dart';

/// App-bar action: downloads the selected range as CSV and opens the share
/// sheet. Disabled with a spinner while it runs; a failure is a snackbar.
class ExportAction extends ConsumerWidget {
  const ExportAction({required this.range, super.key});

  final SalesRange range;

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(salesExportProvider.notifier).run(range);
    } on ApiException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(PartnerSalesMessages.exportFailed(e))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(salesExportProvider);
    return IconButton(
      tooltip: busy ? 'Exporting CSV' : 'Export CSV',
      constraints: const BoxConstraints(
        minWidth: SfSizes.minTouchTarget,
        minHeight: SfSizes.minTouchTarget,
      ),
      onPressed: busy ? null : () => _export(context, ref),
      icon: busy
          ? const SizedBox.square(
              dimension: SfSizes.iconMd,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Icon(Icons.ios_share),
    );
  }
}
