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
import 'package:studyfuel/features/browse/data/merchant.dart';
import 'package:studyfuel/features/browse/merchant_details_body.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// Merchant (stall) page. [id] is null when the link's id is not a number.
class MerchantDetailsScreen extends ConsumerWidget {
  const MerchantDetailsScreen({required this.id, super.key});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    return Scaffold(
      appBar: AppBar(
        leading: const BrowseBackButton(),
        title: const Text('Partner'),
      ),
      body: SafeArea(
        top: false,
        child: id == null
            ? const BrowseNotFound.shop()
            : BrowseAsyncView<Merchant>(
                value: ref.watch(merchantDetailProvider(id)),
                loading: const BrowseLoading(
                  label: 'Loading partner',
                  child: _MerchantSkeleton(),
                ),
                error: (e) => isNotFound(e)
                    ? const BrowseNotFound.shop()
                    : BrowseErrorView(
                        error: e,
                        onRetry: () =>
                            ref.invalidate(merchantDetailProvider(id)),
                      ),
                data: (m) => MerchantDetailsBody(merchant: m),
              ),
      ),
    );
  }
}

class _MerchantSkeleton extends StatelessWidget {
  const _MerchantSkeleton();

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
            SfSkeleton.line(width: 220, height: 28),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.line(width: 140),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.line(width: 80, height: 24),
            SizedBox(height: SfSpacing.xl),
            SfSkeleton.box(height: 120),
            SizedBox(height: SfSpacing.xl),
            SfSkeleton.box(height: 112),
          ],
        ),
      ),
    ),
  );
}
