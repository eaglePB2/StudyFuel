import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_food.dart';
import 'package:studyfuel/features/merchant_menu/data/partner_menu_repository.dart';
import 'package:studyfuel/features/merchant_menu/partner_menu_messages.dart';
import 'package:studyfuel/features/profile/providers/profile_providers.dart';

/// The Menu tab: rows, chip counts, filter and search. [loaded] is false until
/// the first answer; a later failure keeps the rows and sets [error].
class MenuState {
  const MenuState({
    this.items = const [],
    this.counts = const MenuCounts(),
    this.lowStockThreshold = 5,
    this.filter = MenuFilter.all,
    this.q = '',
    this.loaded = false,
    this.error,
    this.busy = const {},
  });

  final List<PartnerFood> items;
  final MenuCounts counts;
  final int lowStockThreshold;
  final MenuFilter filter;
  final String q;
  final bool loaded;
  final ApiException? error;

  /// Ids with a request in flight (their switch is disabled).
  final Set<int> busy;

  MenuState copyWith({
    List<PartnerFood>? items,
    MenuCounts? counts,
    int? lowStockThreshold,
    MenuFilter? filter,
    String? q,
    bool? loaded,
    ApiException? error,
    bool clearError = false,
    Set<int>? busy,
  }) => MenuState(
    items: items ?? this.items,
    counts: counts ?? this.counts,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    filter: filter ?? this.filter,
    q: q ?? this.q,
    loaded: loaded ?? this.loaded,
    error: clearError ? null : (error ?? this.error),
    busy: busy ?? this.busy,
  );
}

final partnerMenuProvider =
    NotifierProvider.autoDispose<PartnerMenuNotifier, MenuState>(
      PartnerMenuNotifier.new,
    );

class PartnerMenuNotifier extends Notifier<MenuState> {
  /// Bumped on every refresh; an older answer is dropped.
  int _gen = 0;

  @override
  MenuState build() {
    // Not inside build: state may not be set while building.
    unawaited(Future<void>.microtask(refresh));
    return const MenuState();
  }

  /// Reloads for the current filter and search. A failure keeps the rows.
  Future<void> refresh() async {
    if (!ref.mounted) return; // a save finishing after the list is gone
    final gen = ++_gen;
    final repo = ref.read(partnerMenuRepositoryProvider);
    try {
      final r = await repo.list(filter: state.filter, q: state.q);
      if (!ref.mounted || gen != _gen) return;
      state = state.copyWith(
        items: r.items,
        counts: r.counts,
        lowStockThreshold: r.lowStockThreshold,
        loaded: true,
        clearError: true,
      );
    } on Object catch (e) {
      if (!ref.mounted || gen != _gen) return;
      state = state.copyWith(error: ApiException.of(e));
    }
  }

  Future<void> setFilter(MenuFilter f) {
    if (f == state.filter) return Future.value();
    state = state.copyWith(filter: f);
    return refresh();
  }

  Future<void> setQuery(String q) {
    final t = q.trim();
    if (t == state.q) return Future.value();
    state = state.copyWith(q: t);
    return refresh();
  }

  /// An admin-hidden food stays under Off whichever way its switch goes.
  MenuCounts _counts(MenuCounts c, PartnerFood food, bool toOn) =>
      food.adminHidden == null ? c.flipped(toOn: toOn) : c;

  /// Flips "On menu" at once, then PATCHes. On failure the row and counts go
  /// back and the message to show is returned; null on success.
  Future<String?> toggle(PartnerFood food) async {
    if (state.busy.contains(food.id)) return null;
    final repo = ref.read(partnerMenuRepositoryProvider);
    final toOn = !food.isActive;
    // A refresh may land mid-PATCH and overwrite the counts, so both outcomes
    // are set from this snapshot, never by flipping the current counts.
    final before = state.counts;
    state = state.copyWith(
      items: _replace(food.copyWith(isActive: toOn)),
      counts: _counts(before, food, toOn),
      busy: {...state.busy, food.id},
    );
    try {
      final saved = await repo.update(food.id, {'is_active': toOn});
      if (ref.mounted) {
        state = state.copyWith(
          items: _replace(saved),
          counts: _counts(before, food, toOn),
        );
        unawaited(refresh());
      }
      return null;
    } on Object catch (e) {
      final api = ApiException.of(e);
      if (ref.mounted) {
        state = state.copyWith(items: _replace(food), counts: before);
        unawaited(refresh());
      }
      return PartnerMenuMessages.messageFor(api);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(busy: {...state.busy}..remove(food.id));
      }
    }
  }

  /// Sets an absolute stock. Throws [ApiException] (the sheet shows it).
  Future<void> setStock(PartnerFood food, int stock) async {
    final repo = ref.read(partnerMenuRepositoryProvider);
    try {
      final saved = await repo.update(food.id, {'stock': stock});
      if (ref.mounted) state = state.copyWith(items: _replace(saved));
      unawaited(refresh());
    } on Object catch (e) {
      throw ApiException.of(e);
    }
  }

  List<PartnerFood> _replace(PartnerFood food) => [
    for (final f in state.items) f.id == food.id ? food : f,
  ];
}

/// One food for the edit form.
final partnerFoodProvider = FutureProvider.autoDispose.family<PartnerFood, int>(
  (ref, id) => ref.watch(partnerMenuRepositoryProvider).get(id),
  retry: (_, _) => null,
);

/// Suggestions for the tag input; [q] is already normalised (empty = all).
final tagSuggestionsProvider = FutureProvider.autoDispose
    .family<List<PartnerTag>, String>(
      (ref, q) => ref.watch(partnerMenuRepositoryProvider).tags(q),
      retry: (_, _) => null,
    );

/// Food photos are picked at up to 1600 px; the server crops to a square.
/// Overridden in tests (same type as the avatar picker).
final foodImagePickerProvider = Provider<PickImage>(
  (ref) =>
      (source) => ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
      ),
);
