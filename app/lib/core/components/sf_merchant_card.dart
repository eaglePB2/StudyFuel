import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_image_placeholder.dart';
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
    this.tags = const [],
    this.onTap,
    super.key,
  });

  final String name;
  final bool isOpen;

  /// Cuisine / tags, joined with a middle dot.
  final List<String> tags;
  final VoidCallback? onTap;

  /// The merged screen-reader label.
  String get semanticLabel =>
      [name, if (isOpen) 'open' else 'closed', ...tags].join(', ');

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
                  const SfImagePlaceholder(icon: Icons.storefront),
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
