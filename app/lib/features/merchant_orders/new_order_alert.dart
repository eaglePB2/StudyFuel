import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/core/tokens/order_status.dart';
import 'package:studyfuel/features/merchant_orders/data/partner_order.dart';
import 'package:studyfuel/features/merchant_orders/providers/partner_orders_providers.dart';
import 'package:studyfuel/features/orders/data/orders_repository.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// Ids that are in [current] but were not in [previous]. No [previous]
/// snapshot (the first load) means nothing is new.
Set<int> newPaidIds(Set<int>? previous, Set<int> current) =>
    previous == null ? const {} : current.difference(previous);

/// Sound and vibration of a new order. Faked in tests.
abstract interface class AlertPlayer {
  Future<void> play();
}

/// A bundled two-note tone (tool/generate_alert_sound.dart) and a vibration.
/// Either failing must never break the screen.
class DeviceAlertPlayer implements AlertPlayer {
  final _audio = AudioPlayer();

  @override
  Future<void> play() async {
    try {
      await HapticFeedback.vibrate();
      await _audio.play(AssetSource('sounds/new_order.wav'));
    } on Object {
      // shortcut: a missing audio device or a disabled haptic is silent.
    }
  }

  Future<void> dispose() => _audio.dispose();
}

final alertPlayerProvider = Provider<AlertPlayer>((ref) {
  final player = DeviceAlertPlayer();
  ref.onDispose(player.dispose);
  return player;
});

const alertMutedKey = 'partner_alert_muted';

/// Mute toggle for the new-order alert, kept in shared_preferences.
class AlertMuteNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(alertMutedKey) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(alertMutedKey, state);
  }
}

final alertMutedProvider = NotifierProvider<AlertMuteNotifier, bool>(
  AlertMuteNotifier.new,
);

/// Paid orders that arrived since the cook last dismissed the banner. Alerts
/// (sound and vibration, unless muted) once per newly seen id. Dropped with
/// the Orders screen, so re-opening it starts a fresh baseline.
class NewOrderAlertNotifier extends Notifier<List<PartnerOrder>> {
  /// Paid ids of the last good load; null until one arrives.
  Set<int>? _baseline;

  @override
  List<PartnerOrder> build() {
    ref.listen(partnerOrdersProvider(OrdersScope.active), (_, next) {
      // A failed refresh keeps the rows and the baseline.
      if (next.status != PagedStatus.loaded || next.error != null) return;
      final paid = [
        for (final o in next.items)
          if (o.status == OrderStatus.paid) o,
      ];
      final fresh = newPaidIds(_baseline, {for (final o in paid) o.id});
      _baseline = {for (final o in paid) o.id};
      if (fresh.isEmpty) return;
      state = [...state, ...paid.where((o) => fresh.contains(o.id))];
      if (!ref.read(alertMutedProvider)) {
        unawaited(ref.read(alertPlayerProvider).play());
      }
    });
    return const [];
  }

  void dismiss() => state = const [];
}

final newOrderAlertProvider =
    NotifierProvider.autoDispose<NewOrderAlertNotifier, List<PartnerOrder>>(
      NewOrderAlertNotifier.new,
    );
