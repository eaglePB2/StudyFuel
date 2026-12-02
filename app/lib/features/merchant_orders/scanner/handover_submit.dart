import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_orders_repository.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart'
    show OrdersScope;

typedef HandoverSubmit = Future<HandoverResult> Function({
  String? pickupToken,
  String? code,
});

/// The one handover path: the scanner, the typed-code sheet and the
/// integration test all call it with exactly one of a pickup token (the part
/// after `studyfuel:pickup:`) or the six characters after `SF-`. Never
/// throws; other errors come back as [HandoverFailed]. Reloads both order
/// lists when the order was (or already had been) handed over.
final handoverSubmitProvider = Provider<HandoverSubmit>(
  (ref) => ({String? pickupToken, String? code}) async {
    try {
      final result = await ref
          .read(partnerOrdersRepositoryProvider)
          .handover(pickupToken: pickupToken, code: code);
      if (result is! HandoverNotFound) {
        ref.invalidate(partnerOrdersProvider(OrdersScope.active));
        ref.invalidate(partnerOrdersProvider(OrdersScope.history));
      }
      return result;
    } on ApiException catch (e) {
      return HandoverFailed(e);
    }
  },
);
