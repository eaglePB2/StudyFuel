import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store_repository.dart';

/// "Now" for the pause countdown. Overridden in tests.
final storeClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The countdown label refreshes this often.
const _tickEvery = Duration(minutes: 1);

/// The one shared Store state: the Orders chip and the Store tab both watch
/// it, so they cannot disagree. [store] is null until the first answer; a
/// later failure keeps the store and sets [error].
class StoreState {
  const StoreState({required this.now, this.store, this.error});

  final DateTime now;
  final PartnerStore? store;
  final ApiException? error;

  /// A timed pause that has run out no longer counts, as on the server.
  bool get isPaused {
    final p = store?.pause;
    if (p == null || !p.paused) return false;
    final until = p.pausedUntil;
    return until == null || until.isAfter(now);
  }

  /// End of a running timed pause; null when not paused or until reopened.
  DateTime? get pausedUntil => isPaused ? store?.pause.pausedUntil : null;

  StoreState copyWith({
    DateTime? now,
    PartnerStore? store,
    ApiException? error,
  }) => StoreState(
    now: now ?? this.now,
    store: store ?? this.store,
    error: error,
  );
}

final partnerStoreProvider =
    NotifierProvider.autoDispose<PartnerStoreNotifier, StoreState>(
      PartnerStoreNotifier.new,
    );

class PartnerStoreNotifier extends Notifier<StoreState> {
  Timer? _timer;

  DateTime _now() => ref.read(storeClockProvider)();

  @override
  StoreState build() {
    ref.onDispose(() => _timer?.cancel());
    // Not inside build: state may not be set while building.
    unawaited(Future<void>.microtask(refresh));
    return StoreState(now: _now());
  }

  /// Reloads the store. A failure keeps what is shown.
  Future<void> refresh() async {
    final repo = ref.read(partnerStoreRepositoryProvider);
    try {
      _set(await repo.get());
    } on Object catch (e) {
      if (ref.mounted) state = state.copyWith(error: ApiException.of(e));
    }
  }

  /// Runs a mutation and shows the Store it returns. Throws [ApiException].
  Future<void> _mutate(
    Future<PartnerStore> Function(PartnerStoreRepository repo) call,
  ) async {
    final repo = ref.read(partnerStoreRepositoryProvider);
    try {
      _set(await call(repo));
    } on Object catch (e) {
      throw ApiException.of(e);
    }
  }

  Future<void> pause(int? minutes) => _mutate((r) => r.pause(minutes));

  Future<void> resume() => _mutate((r) => r.resume());

  Future<void> saveProfile(Map<String, dynamic> patch) =>
      _mutate((r) => r.update(patch));

  Future<void> saveHours(List<Map<String, dynamic>> hours) =>
      _mutate((r) => r.setHours(hours));

  Future<void> uploadImage({required String path, required String filename}) =>
      _mutate((r) => r.uploadImage(path: path, filename: filename));

  Future<void> removeImage() => _mutate((r) => r.removeImage());

  void _set(PartnerStore store) {
    if (!ref.mounted) return;
    state = StoreState(now: _now(), store: store);
    _arm();
  }

  /// One local timer per running timed pause: it ticks the countdown and, once
  /// the pause has run out, refetches a single time. No polling.
  /// shortcut: a timer that overslept in the background fires on resume, which
  /// is when the check happens; no lifecycle observer.
  void _arm() {
    _timer?.cancel();
    final until = state.pausedUntil;
    if (until == null) return;
    final left = until.difference(state.now);
    _timer = Timer(left < _tickEvery ? left : _tickEvery, _onTimer);
  }

  void _onTimer() {
    if (!ref.mounted) return;
    final until = state.pausedUntil;
    state = state.copyWith(now: _now());
    if (until != null && !until.isAfter(state.now)) {
      unawaited(refresh());
    } else {
      _arm();
    }
  }
}
