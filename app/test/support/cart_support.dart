import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/features/cart/cart_notifier.dart';
import 'package:studyfuel/features/cart/cart_state.dart';

/// A [SharedPreferences] backed by memory, optionally holding [stored].
Future<SharedPreferences> testPrefs([Map<String, Object> stored = const {}]) {
  SharedPreferences.setMockInitialValues(stored);
  return SharedPreferences.getInstance();
}

/// Override for [sharedPreferencesProvider] with an empty in-memory store.
Future<Override> emptyPrefsOverride() async =>
    sharedPreferencesProvider.overrideWithValue(await testPrefs());

/// `SharedPreferences` content for a cart.
Map<String, Object> storedCart(CartState cart) => {
  CartNotifier.storageKey: jsonEncode(cart.toJson()),
};
