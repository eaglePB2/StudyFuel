import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/cart/cart_line.dart';
import 'package:studyfuel/features/cart/cart_state.dart';

/// Whose cart this is: the signed-in user's id, null when nobody is signed in.
final cartOwnerProvider = Provider<int?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.user?.id)),
);

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

/// The cart, kept on the phone only (server prices everything at checkout).
class CartNotifier extends Notifier<CartState> {
  /// One stored cart per user, so accounts on one phone never share a cart.
  static String keyFor(int userId) => 'cart.v1.$userId';

  late SharedPreferences _prefs;
  int? _owner;

  /// The signed-in user's cart; changing user rebuilds with that user's cart.
  /// Signing out (logout, expired session) deletes the stored cart of the user
  /// who left.
  @override
  CartState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final previous = _owner;
    final owner = _owner = ref.watch(cartOwnerProvider);
    if (previous != null && owner == null) {
      unawaited(_prefs.remove(keyFor(previous)));
    }
    final raw = owner == null ? null : _prefs.getString(keyFor(owner));
    if (raw == null) return const CartState();
    try {
      return CartState.tryParse(jsonDecode(raw)) ?? const CartState();
    } on FormatException {
      return const CartState();
    }
  }

  /// Adds [line], merging quantity into an existing line (cap 20). The caller
  /// asks the user first when [CartState.isOtherStall]; this then replaces.
  /// Returns false, changing nothing, when [line] would be a new line past
  /// [CartState.maxLines].
  bool add({
    required int merchantId,
    required String merchantName,
    required CartLine line,
  }) {
    if (state.isOtherStall(merchantId)) {
      replaceWithStall(
        merchantId: merchantId,
        merchantName: merchantName,
        line: line,
      );
      return true;
    }
    final existing = state.lineFor(line.foodId);
    if (existing == null && state.lines.length >= CartState.maxLines) {
      return false;
    }
    final lines = existing == null
        ? [...state.lines, _capped(line)]
        : [
            for (final l in state.lines)
              l.foodId == line.foodId ? _capped(l, extra: line.qty) : l,
          ];
    _set(
      CartState(
        merchantId: merchantId,
        merchantName: merchantName,
        lines: lines,
      ),
    );
    return true;
  }

  /// Sets a line's quantity (cap 20); 0 or less removes it.
  void setQty(int foodId, int qty) {
    if (qty <= 0) return remove(foodId);
    _setLines([
      for (final l in state.lines)
        l.foodId == foodId ? l.copyWith(qty: qty.clamp(1, CartLine.maxQty)) : l,
    ]);
  }

  void remove(int foodId) => _setLines([
    for (final l in state.lines)
      if (l.foodId != foodId) l,
  ]);

  /// Puts back a removed [line] at [index] (undo).
  void restore({
    required int merchantId,
    required String merchantName,
    required CartLine line,
    required int index,
  }) {
    if (state.isOtherStall(merchantId) || state.lineFor(line.foodId) != null) {
      return;
    }
    final lines = [...state.lines]
      ..insert(index.clamp(0, state.lines.length), line);
    _set(
      CartState(
        merchantId: merchantId,
        merchantName: merchantName,
        lines: lines,
      ),
    );
  }

  void replaceWithStall({
    required int merchantId,
    required String merchantName,
    required CartLine line,
  }) => _set(
    CartState(
      merchantId: merchantId,
      merchantName: merchantName,
      lines: [_capped(line)],
    ),
  );

  void clear() => _set(const CartState());

  void updateCachedPrice(int foodId, int priceSen) {
    final line = state.lineFor(foodId);
    if (line == null || line.cachedPriceSen == priceSen) return;
    _setLines([
      for (final l in state.lines)
        l.foodId == foodId ? l.copyWith(cachedPriceSen: priceSen) : l,
    ]);
  }

  CartLine _capped(CartLine l, {int extra = 0}) =>
      l.copyWith(qty: (l.qty + extra).clamp(1, CartLine.maxQty));

  void _setLines(List<CartLine> lines) => _set(
    lines.isEmpty
        ? const CartState()
        : CartState(
            merchantId: state.merchantId,
            merchantName: state.merchantName,
            lines: lines,
          ),
  );

  void _set(CartState next) {
    state = next;
    final owner = _owner;
    if (owner == null) return;
    if (next.isEmpty) {
      unawaited(_prefs.remove(keyFor(owner)));
    } else {
      unawaited(_prefs.setString(keyFor(owner), jsonEncode(next.toJson())));
    }
  }
}
