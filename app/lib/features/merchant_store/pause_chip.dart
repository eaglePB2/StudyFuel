import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_store/pause_label.dart';
import 'package:studyfuel/features/merchant_store/pause_sheet.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

/// Order status of the stall in the Orders app bar: tap to pause or resume.
/// While the store loads (or failed) it shows a neutral "Order status" and
/// never blocks the queue; after a failure a tap retries.
class PauseChip extends ConsumerWidget {
  const PauseChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(partnerStoreProvider);
    final loaded = s.store != null;
    final failed = s.error != null;
    final String label;
    final SfStatusPill pill;
    if (!loaded) {
      label = 'Order status';
      pill = const SfStatusPill(label: 'Order status', icon: Icons.storefront);
    } else {
      label = pauseLabel(context, s);
      pill = SfStatusPill(
        label: label,
        icon: s.isPaused ? Icons.pause_circle : Icons.check_circle,
        tone: s.isPaused ? SfStatusPillTone.warning : SfStatusPillTone.positive,
      );
    }
    // Loading does nothing; a failed load retries; a loaded chip opens the sheet.
    final VoidCallback? onTap = loaded
        ? () => showPauseSheet(context)
        : (failed ? ref.read(partnerStoreProvider.notifier).refresh : null);
    final spoken = loaded
        ? 'Order status: $label. Tap to change.'
        : (failed
              ? 'Order status unavailable. Tap to retry.'
              : 'Order status loading');
    return Semantics(
      button: onTap != null,
      label: spoken,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: const Key('pause-chip'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(SfSizes.minTouchTarget),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SfSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SfSpacing.xs),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: pill,
            ),
          ),
        ),
      ),
    );
  }
}
