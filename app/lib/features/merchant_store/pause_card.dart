import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_store/pause_label.dart';
import 'package:studyfuel/features/merchant_store/pause_sheet.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

/// The pause control at the top of the Store tab: the same state and the same
/// sheet as the Orders chip, with a short explanation and the time left.
class PauseCard extends ConsumerWidget {
  const PauseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(partnerStoreProvider);
    final text = Theme.of(context).textTheme;
    final until = s.pausedUntil;
    final left = until == null
        ? null
        : (until.difference(s.now).inSeconds / 60).ceil();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  s.isPaused ? Icons.pause_circle : Icons.check_circle,
                  color: context.sf.textSecondary,
                ),
                const SizedBox(width: SfSpacing.sm),
                Expanded(
                  child: Text(pauseLabel(context, s), style: text.titleMedium),
                ),
              ],
            ),
            if (left != null)
              Text(
                '$left min left',
                key: const Key('pause-left'),
                style: text.bodyMedium?.copyWith(
                  color: context.sf.textSecondary,
                ),
              ),
            const SizedBox(height: SfSpacing.xs),
            Text(
              "Students can't place new orders while paused. Orders already "
              'paid carry on.',
              style: text.bodyMedium?.copyWith(color: context.sf.textSecondary),
            ),
            const SizedBox(height: SfSpacing.md),
            SfButton(
              key: const Key('pause-card-button'),
              label: s.isPaused ? 'Change or resume' : 'Pause new orders',
              icon: Icons.pause_circle_outline,
              variant: SfButtonVariant.tonal,
              onPressed: () => showPauseSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}
