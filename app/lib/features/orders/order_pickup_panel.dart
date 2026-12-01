import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/theme/sf_text.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// The pickup QR with the order code beneath as a typed fallback.
class OrderPickupPanel extends StatelessWidget {
  const OrderPickupPanel({
    required this.orderCode,
    required this.pickupToken,
    super.key,
  });

  final String orderCode;
  final String pickupToken;

  /// What the stall's scanner reads (docs/api/orders-v1.md).
  static String payload(String token) => 'studyfuel:pickup:$token';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SfQrPanel(
          data: payload(pickupToken),
          semanticLabel: 'Pickup QR code for order $orderCode',
        ),
        const SizedBox(height: SfSpacing.md),
        Text('Or read out this code', style: text.bodyMedium),
        Semantics(
          label: spokenCode(orderCode),
          excludeSemantics: true,
          child: SelectableText(
            orderCode,
            style: SfText.tabular(
              text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
