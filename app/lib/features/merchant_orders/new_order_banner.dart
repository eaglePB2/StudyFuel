import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';

/// "New order SF-7K3Q9P" or "3 new orders", until the cook dismisses it. A
/// live region (via [SfInlineBanner]), so it is announced when it appears.
class NewOrderBanner extends StatelessWidget {
  const NewOrderBanner({
    required this.orders,
    required this.onDismiss,
    super.key,
  });

  final List<PartnerOrder> orders;
  final VoidCallback onDismiss;

  static String messageFor(List<PartnerOrder> orders) => orders.length == 1
      ? 'New order ${orders.single.code}'
      : '${orders.length} new orders';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SfInlineBanner(
        message: messageFor(orders),
        variant: SfBannerVariant.success,
      ),
      Align(
        alignment: Alignment.centerRight,
        child: SfButton(
          label: 'Dismiss',
          variant: SfButtonVariant.text,
          onPressed: onDismiss,
        ),
      ),
    ],
  );
}
