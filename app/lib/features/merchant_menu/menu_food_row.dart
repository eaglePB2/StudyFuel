import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';

enum _RowAction { quickStock, edit }

/// One food of the Menu tab. Tap = edit, long-press = quick stock. The
/// switch and the overflow menu are separate, 48 dp, labelled nodes; the rest
/// of the row reads as one sentence.
class MenuFoodRow extends StatelessWidget {
  const MenuFoodRow({
    required this.food,
    required this.busy,
    required this.onToggle,
    required this.onEdit,
    required this.onQuickStock,
    super.key,
  });

  final PartnerFood food;

  /// A switch request is in flight: the switch is disabled.
  final bool busy;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onQuickStock;

  static const double _thumb = 56;

  /// "Nasi Lemak, RM 8.50, 3 left, low stock, on the menu".
  String get spoken => [
    food.name,
    SfPrice.format(food.priceSen),
    SfStockLine.spoken(food.stock, low: food.lowStock),
    // One status phrase: an admin hide overrides the stall's own switch.
    if (food.adminHidden != null)
      'hidden by admin'
    else
      food.isActive ? 'on the menu' : 'off the menu',
  ].join(', ');

  Widget _image(BuildContext context) {
    final url = food.imageUrl;
    const placeholder = SfImagePlaceholder(
      icon: Icons.restaurant_menu,
      size: _thumb,
    );
    final px = (_thumb * MediaQuery.devicePixelRatioOf(context)).round();
    final image = url == null
        ? placeholder
        : ClipRRect(
            borderRadius: SfRadius.mdAll,
            child: Image.network(
              url,
              width: _thumb,
              height: _thumb,
              cacheWidth: px,
              cacheHeight: px,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder,
            ),
          );
    return food.countsAsOn ? image : Opacity(opacity: 0.6, child: image);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Off-menu rows use the secondary text colour (AA) rather than opacity.
    final dim = food.countsAsOn ? null : context.sf.textSecondary;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: SfSpacing.lg,
        vertical: SfSpacing.xs,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              label: spoken,
              onTap: onEdit,
              onLongPress: onQuickStock,
              excludeSemantics: true,
              child: InkWell(
                key: Key('food-row-${food.id}'),
                onTap: onEdit,
                onLongPress: onQuickStock,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 72),
                  child: Padding(
                    padding: const EdgeInsets.all(SfSpacing.md),
                    child: Row(
                      children: [
                        _image(context),
                        const SizedBox(width: SfSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                food.name,
                                style: text.titleMedium?.copyWith(color: dim),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SfPrice(
                                sen: food.priceSen,
                                style: text.bodyLarge?.copyWith(color: dim),
                              ),
                              const SizedBox(height: SfSpacing.xs),
                              Wrap(
                                spacing: SfSpacing.sm,
                                runSpacing: SfSpacing.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  SfStockLine(
                                    stock: food.stock,
                                    low: food.lowStock,
                                  ),
                                  if (!food.isActive)
                                    const SfStatusPill(
                                      label: 'Off menu',
                                      icon: Icons.visibility_off_outlined,
                                    ),
                                  if (food.adminHidden != null)
                                    const SfHiddenByAdminBadge(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: SfSizes.minTouchTarget,
              minHeight: SfSizes.minTouchTarget,
            ),
            child: Semantics(
              container: true,
              label: 'On the menu: ${food.name}',
              child: Switch(
                key: Key('food-switch-${food.id}'),
                value: food.isActive,
                onChanged: busy ? null : (_) => onToggle(),
              ),
            ),
          ),
          PopupMenuButton<_RowAction>(
            key: Key('food-more-${food.id}'),
            tooltip: 'More actions for ${food.name}',
            constraints: const BoxConstraints(
              minWidth: SfSizes.minTouchTarget,
              minHeight: SfSizes.minTouchTarget,
            ),
            onSelected: (a) => switch (a) {
              _RowAction.quickStock => onQuickStock(),
              _RowAction.edit => onEdit(),
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _RowAction.quickStock,
                child: Text('Quick stock'),
              ),
              PopupMenuItem(value: _RowAction.edit, child: Text('Edit')),
            ],
          ),
        ],
      ),
    );
  }
}
