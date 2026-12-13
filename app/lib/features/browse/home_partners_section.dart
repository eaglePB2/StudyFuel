import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_section_error.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/browse/merchant_status.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// Horizontal partner row. Card width and row height follow the text scale
/// (nothing is clipped at 2.0x).
class HomePartnersSection extends ConsumerWidget {
  const HomePartnersSection({super.key});

  static const double _baseCardWidth = 260;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrowseAsyncView<List<MerchantSummary>>(
      value: ref.watch(merchantsProvider),
      loading: const BrowseLoading(
        label: 'Loading partners',
        child: _PartnersSkeleton(),
      ),
      error: (e) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
        child: BrowseSectionError(
          error: e,
          onRetry: () => ref.invalidate(merchantsProvider),
        ),
      ),
      data: (merchants) {
        if (merchants.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
            child: Text(
              'No partners yet.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: context.sf.textSecondary),
            ),
          );
        }
        final width = _cardWidth(context);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final m in merchants)
                  Padding(
                    padding: const EdgeInsets.only(right: SfSpacing.sm),
                    child: SizedBox(
                      width: width,
                      child: _PartnerCard(merchant: m),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static double _cardWidth(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(_baseCardWidth);
    final screen = MediaQuery.sizeOf(context).width - 2 * SfSpacing.lg;
    return scaled < screen ? scaled : screen;
  }
}

class _PartnerCard extends ConsumerWidget {
  const _PartnerCard({required this.merchant});

  final MerchantSummary merchant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = merchant;
    final paused = isPausedNow(
      ref,
      m,
      onEnded: () => ref.invalidate(merchantsProvider),
    );
    return SfMerchantCard(
      name: m.name,
      isOpen: m.isOpenNow,
      isPaused: paused,
      pausedBackAt: pausedBackAt(context, m, paused: paused),
      tags: m.tags,
      imageUrl: m.imageUrl,
      onTap: () => context.push(Routes.merchantDetails(m.id)),
    );
  }
}

class _PartnersSkeleton extends StatelessWidget {
  const _PartnersSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: SfSpacing.lg),
    child: Row(
      children: [
        Expanded(child: SfSkeleton.box(height: 104)),
        SizedBox(width: SfSpacing.sm),
        Expanded(child: SfSkeleton.box(height: 104)),
      ],
    ),
  );
}
