import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_network_image.dart';
import 'package:studyfuel/core/components/sf_status_pill.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Merchant (stall) list item: image slot, name, cuisine/tags, open state.
/// One screen-reader node: "Kopi Corner, open, coffee, breakfast". A closed
/// stall gets a quieter name; the "Closed" label carries the meaning.
class SfMerchantCard extends StatelessWidget {
  const SfMerchantCard({
    required this.name,
    required this.isOpen,
    this.isPaused = false,
    this.pausedBackAt,
    this.tags = const [],
    this.imageUrl,
    this.imageProvider,
    this.onTap,
    super.key,
  });

  final String name;
  final bool isOpen;

  /// Paused stalls show "Paused" instead of Open / Closed; [pausedBackAt] is a
  /// clock label like `14:30`.
  final bool isPaused;
  final String? pausedBackAt;

  /// Cuisine / tags, joined with a middle dot.
  final List<String> tags;

  /// Photo; the placeholder shows when null, loading or broken.
  final String? imageUrl;

  /// Overrides [imageUrl] (Widgetbook, tests).
  final ImageProvider? imageProvider;
  final VoidCallback? onTap;

  /// The merged screen-reader label.
  String get semanticLabel => [
    name,
    if (isPaused)
      pausedBackAt == null ? 'paused' : 'paused, back at $pausedBackAt'
    else if (isOpen)
      'open'
    else
      'closed',
    ...tags,
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SfSizes.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(SfSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SfNetworkImage(
                    url: imageUrl,
                    provider: imageProvider,
                    fallbackIcon: Icons.storefront,
                  ),
                  const SizedBox(width: SfSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: text.titleMedium?.copyWith(
                            color: isOpen ? null : context.sf.textSecondary,
                          ),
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
                        if (isPaused)
                          SfStatusPill.paused(backAt: pausedBackAt)
                        else
                          SfStatusPill.ofOpen(isOpen: isOpen),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
