import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_button.dart';
import 'package:studyfuel/core/components/sf_status_badge.dart';
import 'package:studyfuel/core/components/sf_status_pill.dart';
import 'package:studyfuel/core/theme/sf_context_x.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// A stall order: code, customer and items large enough to read at arm length,
/// and the one action that moves it forward. Nothing is truncated, so it
/// grows with the text scale.
///
/// The info part is one merged screen-reader node ([semanticLabel]); the
/// action is its own node. The button wears the colour of the status it
/// leads to.
class SfPartnerOrderCard extends StatelessWidget {
  const SfPartnerOrderCard({
    required this.orderCode,
    required this.customer,
    required this.items,
    required this.status,
    required this.ageLabel,
    required this.semanticLabel,
    this.pickupLabel,
    this.actionLabel,
    this.onAction,
    this.isActionLoading = false,
    this.highlight = false,
    super.key,
  });

  final String orderCode;
  final String customer;

  /// Quantity first, shown bold: "2 x Nasi Lemak".
  final List<({int quantity, String name})> items;
  final OrderStatus status;

  /// Pre-formatted age, e.g. `12 minutes ago`.
  final String ageLabel;

  /// Spoken summary of the info part, e.g. "Order S F, 7, K ..., preparing".
  final String semanticLabel;

  /// When the student collects: `Pickup 12:30` or `ASAP`; null hides it.
  final String? pickupLabel;

  /// Text of the action button; null hides it.
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isActionLoading;

  /// Tints the card (a newly arrived order). Fades unless animations are off.
  final bool highlight;

  /// The status an action leads to, whose colour the button takes.
  static OrderStatus _target(OrderStatus s) => switch (s) {
    OrderStatus.paid => OrderStatus.preparing,
    OrderStatus.preparing => OrderStatus.ready,
    _ => OrderStatus.collected,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final sf = context.sf;
    final target = _target(status).colors(sf);
    final label = actionLabel;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: SfRadius.lgAll),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        color: highlight ? sf.pending.bg.withValues(alpha: 0.2) : null,
        padding: const EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              label: semanticLabel,
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: SfSpacing.sm,
                    runSpacing: SfSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SfStatusBadge(status: status),
                      if (pickupLabel != null)
                        SfStatusPill(label: pickupLabel!, icon: Icons.schedule),
                      Text(
                        ageLabel,
                        style: text.bodyMedium?.copyWith(
                          color: sf.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SfSpacing.sm),
                  Text(
                    orderCode,
                    style: SfText.tabular(
                      text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(customer, style: text.titleMedium),
                  const SizedBox(height: SfSpacing.sm),
                  for (final i in items)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${i.quantity} x ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: i.name),
                        ],
                      ),
                      style: text.titleMedium,
                    ),
                ],
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: SfSpacing.lg),
              Theme(
                data: theme.copyWith(
                  filledButtonTheme: FilledButtonThemeData(
                    style: FilledButton.styleFrom(
                      backgroundColor: target.bg,
                      foregroundColor: target.fg,
                      minimumSize: const Size.fromHeight(SfSizes.primaryAction),
                      textStyle: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                child: SfButton(
                  label: label,
                  fullWidth: true,
                  isLoading: isActionLoading,
                  onPressed: onAction,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
