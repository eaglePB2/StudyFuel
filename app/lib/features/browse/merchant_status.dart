import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/browse/data/merchant_summary.dart';
import 'package:studyfuel/features/checkout/providers/payment_notifier.dart';
import 'package:studyfuel/features/orders/orders_format.dart';

/// True once the app clock reaches [until]. Whoever watches it is rebuilt at
/// that instant, not at the next unrelated rebuild.
final pauseEndedProvider = Provider.autoDispose.family<bool, DateTime>((
  ref,
  until,
) {
  final wait = until.difference(ref.watch(clockProvider)());
  if (wait <= Duration.zero) return true;
  final timer = Timer(wait, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return false;
});

/// Whether [m] is paused right now. The server's `is_paused` is a snapshot;
/// a timed pause stops counting when `paused_until` passes. [onEnded] runs
/// then, to reload the stall (its `is_open_now` was false only because of
/// the pause).
bool isPausedNow(WidgetRef ref, MerchantSummary m, {VoidCallback? onEnded}) {
  final until = m.pausedUntil;
  if (!m.isPaused) return false;
  if (until == null) return true;
  ref.listen(pauseEndedProvider(until), (_, ended) {
    if (ended) onEnded?.call();
  });
  return !ref.watch(pauseEndedProvider(until));
}

/// Clock label of the end of a timed pause (`14:30`), or null.
String? pausedBackAt(
  BuildContext context,
  MerchantSummary m, {
  required bool paused,
}) {
  final until = m.pausedUntil;
  return paused && until != null ? clockLabel(context, until) : null;
}

/// "Paused" replaces Open / Closed while the stall pauses new orders.
SfStatusPill merchantStatusPill(
  BuildContext context,
  MerchantSummary m, {
  required bool paused,
}) => paused
    ? SfStatusPill.paused(backAt: pausedBackAt(context, m, paused: true))
    : SfStatusPill.ofOpen(isOpen: m.isOpenNow);
