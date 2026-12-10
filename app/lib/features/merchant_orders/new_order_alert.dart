import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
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

/// A bundled two-note tone (tool/generate_alert_sound.dart) and a three-pulse
/// vibration (a single `vibrate` is weak or silent on many Android phones).
/// Either failing must never break the screen; it is logged in debug only.
class DeviceAlertPlayer implements AlertPlayer {
  /// [sound] is a test seam: the audio plugin has no host in unit tests.
  DeviceAlertPlayer({
    this.gap = const Duration(milliseconds: 150),
    Future<void> Function()? sound,
  }) : _sound = sound;

  final Duration gap;
  final Future<void> Function()? _sound;
  AudioPlayer? _audio;

  @override
  Future<void> play() => Future.wait([_buzz(), _chime()]);

  Future<void> _buzz() async {
    try {
      for (var i = 0; i < 3; i++) {
        if (i > 0) await Future<void>.delayed(gap);
        await HapticFeedback.heavyImpact();
      }
    } on Object catch (e) {
      _log('haptic', e);
    }
  }

  Future<void> _chime() async {
    try {
      final sound = _sound;
      if (sound != null) return await sound();
      await (_audio ??= AudioPlayer()).play(AssetSource('sounds/new_order.wav'));
    } on Object catch (e) {
      _log('sound', e);
    }
  }

  void _log(String what, Object e) {
    if (kDebugMode) debugPrint('new-order alert $what failed: $e');
  }

  Future<void> dispose() async => _audio?.dispose();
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
