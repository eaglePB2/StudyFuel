import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/partner_orders_messages.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// What the cook chose on a result sheet. Dismissing the sheet gives null.
enum ResultAction { scanNext, retry, done }

/// "Today at 09:40" or "2 Dec 2026, 09:40".
String handedOverLabel(BuildContext context, DateTime when, DateTime now) {
  final local = campusTime(when);
  final campusNow = campusTime(now);
  final today =
      local.year == campusNow.year &&
      local.month == campusNow.month &&
      local.day == campusNow.day;
  final clock = clockLabel(context, when);
  if (today) return 'today at $clock';
  return '${dateLabel(context, when)}, $clock';
}

Future<ResultAction?> showHandoverResult(
  BuildContext context,
  HandoverResult result,
) => showModalBottomSheet<ResultAction>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => _sheetFor(context, result),
);

List<({int quantity, String name})> _lines(PartnerOrder o) => [
  for (final i in o.items) (quantity: i.quantity, name: i.name),
];

Widget _sheetFor(BuildContext context, HandoverResult result) {
  void pop(ResultAction a) => Navigator.of(context).pop(a);
  switch (result) {
    case HandedOver(:final order):
      return SfResultSheet(
        tone: SfResultTone.success,
        title: 'Handed over',
        code: order.code,
        customer: order.customer,
        items: _lines(order),
        primaryLabel: 'Scan next',
        onPrimary: () => pop(ResultAction.scanNext),
        secondaryLabel: 'Done',
        onSecondary: () => pop(ResultAction.done),
      );
    case AlreadyCollected(:final order):
      final at = order.statusTimes.collected;
      return SfResultSheet(
        tone: SfResultTone.warning,
        title: at == null
            ? 'Already handed over'
            : 'Already handed over ${handedOverLabel(context, at, DateTime.now())}',
        code: order.code,
        customer: order.customer,
        items: _lines(order),
        primaryLabel: 'Scan next',
        onPrimary: () => pop(ResultAction.scanNext),
        secondaryLabel: 'Done',
        onSecondary: () => pop(ResultAction.done),
      );
    case HandoverNotFound():
      return SfResultSheet(
        tone: SfResultTone.error,
        title: PartnerOrdersMessages.handoverNotFound,
        primaryLabel: 'Try again',
        onPrimary: () => pop(ResultAction.scanNext),
        secondaryLabel: 'Done',
        onSecondary: () => pop(ResultAction.done),
      );
    case HandoverFailed(:final error):
      return SfResultSheet(
        tone: SfResultTone.error,
        title: "Couldn't hand over",
        message: PartnerOrdersMessages.messageFor(error),
        primaryLabel: 'Retry',
        onPrimary: () => pop(ResultAction.retry),
        secondaryLabel: 'Done',
        onSecondary: () => pop(ResultAction.done),
      );
  }
}
