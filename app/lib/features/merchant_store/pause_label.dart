import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// "Taking orders", "Paused · until 14:30" or "Paused".
String pauseLabel(BuildContext context, StoreState s) {
  if (!s.isPaused) return 'Taking orders';
  final until = s.pausedUntil;
  return until == null
      ? 'Paused'
      : 'Paused · until ${clockLabel(context, until)}';
}
