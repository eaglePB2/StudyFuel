import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_image_placeholder.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Merchant (stall) list item: image slot, name, cuisine/tags, open state.
class SfMerchantCard extends StatelessWidget {
  const SfMerchantCard({
    required this.name,
    required this.isOpen,
    this.tags = const [],
    this.onTap,
    super.key,
  });

  final String name;
  final bool isOpen;

  /// Cuisine / tags, joined with a middle dot.
  final List<String> tags;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SfSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.all(SfSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SfImagePlaceholder(icon: Icons.storefront),
                const SizedBox(width: SfSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: text.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (tags.isNotEmpty)
                        Text(
                          tags.join(' · '),
                          style: text.bodyMedium?.copyWith(
                            color: context.sf.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: SfSpacing.sm),
                      _OpenState(isOpen: isOpen),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OpenState extends StatelessWidget {
  const _OpenState({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sf = context.sf;
    final bg = isOpen ? sf.ready.bg : scheme.surfaceContainerHighest;
    final fg = isOpen ? sf.ready.fg : scheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: SfRadius.fullAll),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SfSpacing.sm + 2,
          vertical: SfSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOpen ? Icons.check_circle : Icons.schedule,
              size: 16,
              color: fg,
            ),
            const SizedBox(width: SfSpacing.xs),
            Text(
              isOpen ? 'Open' : 'Closed',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
