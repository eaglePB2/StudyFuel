import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// Clock label of the end of a timed pause (`14:30`), or null.
String? pausedBackAt(BuildContext context, MerchantSummary m) {
  final until = m.pausedUntil;
  return m.isPaused && until != null ? clockLabel(context, until) : null;
}

/// "Paused" replaces Open / Closed while the stall pauses new orders.
SfStatusPill merchantStatusPill(BuildContext context, MerchantSummary m) =>
    m.isPaused
    ? SfStatusPill.paused(backAt: pausedBackAt(context, m))
    : SfStatusPill.ofOpen(isOpen: m.isOpenNow);
