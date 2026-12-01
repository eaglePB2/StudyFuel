import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/features/checkout/payment_web_view.dart';

typedef PaymentWebViewBuilder = Widget Function(PaymentWebViewSpec spec);

/// Builds the web view. Tests override this with a fake page that calls
/// `spec.allowNavigation(returnUrl)`; no platform web view runs in them.
final paymentWebViewBuilderProvider = Provider<PaymentWebViewBuilder>(
  (ref) =>
      (spec) => PaymentWebView(spec: spec),
);
