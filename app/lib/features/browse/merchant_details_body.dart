import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/data/merchant.dart';
import 'package:studyfuel/features/browse/hours_rows.dart';
import 'package:studyfuel/features/browse/merchant_foods_section.dart';
import 'package:studyfuel/features/browse/merchant_status.dart';
import 'package:studyfuel/features/browse/providers/browse_providers.dart';

/// The loaded merchant page. Shows only what the server sent: open or
/// closed comes from `is_open_now`, and the hours table is not marked for
/// "today" (the app never works out the day or the open state).
class MerchantDetailsBody extends ConsumerWidget {
  const MerchantDetailsBody({required this.merchant, super.key});

  final Merchant merchant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final m = merchant;
    final paused = isPausedNow(
      ref,
      m.summary,
      onEnded: () => ref.invalidate(merchantDetailProvider(m.id)),
    );
    final rows = hoursRowsFor(m.hours);
    final hasContact = m.phone != null || m.email != null || m.address != null;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.all(SfSpacing.lg),
          children: [
            Semantics(
              header: true,
              child: Text(m.name, style: text.headlineSmall),
            ),
            if (m.tags.isNotEmpty) ...[
              const SizedBox(height: SfSpacing.sm),
              Wrap(
                spacing: SfSpacing.sm,
                runSpacing: SfSpacing.xs,
                children: [for (final t in m.tags) SfChip.plain(label: t)],
              ),
            ],
            const SizedBox(height: SfSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: merchantStatusPill(context, m.summary, paused: paused),
            ),
            if (m.description != null) ...[
              const SizedBox(height: SfSpacing.lg),
              Text(m.description!, style: text.bodyLarge),
            ],
            const SizedBox(height: SfSpacing.xl),
            const SfSectionHeader(title: 'Opening hours'),
            if (rows.isEmpty)
              Text(
                'Opening hours are not available.',
                style: text.bodyLarge?.copyWith(
                  color: context.sf.textSecondary,
                ),
              )
            else
              SfHoursTable(rows: rows),
            if (hasContact) ...[
              const SizedBox(height: SfSpacing.xl),
              const SfSectionHeader(title: 'Contact'),
              if (m.phone != null)
                SfInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: m.phone!,
                ),
              if (m.email != null)
                SfInfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: m.email!,
                ),
              if (m.address != null)
                SfInfoRow(
                  icon: Icons.place_outlined,
                  label: 'Address',
                  value: m.address!,
                ),
            ],
            const SizedBox(height: SfSpacing.xl),
            const SfSectionHeader(title: 'Food'),
            MerchantFoodsSection(merchantId: m.id),
          ],
        ),
      ),
    );
  }
}
