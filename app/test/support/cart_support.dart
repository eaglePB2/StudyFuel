import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyfuel/core/storage/shared_preferences_provider.dart';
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

/// The user the cart tests run as (matches `testUser`'s default id).
const cartTestUserId = 1;

/// Override: the cart belongs to [userId] without going through the session.
Override cartOwner([int? userId = cartTestUserId]) =>
    cartOwnerProvider.overrideWithValue(userId);

/// `SharedPreferences` content for a cart of [userId].
Map<String, Object> storedCart(CartState cart, {int userId = cartTestUserId}) =>
    {CartNotifier.keyFor(userId): jsonEncode(cart.toJson())};
