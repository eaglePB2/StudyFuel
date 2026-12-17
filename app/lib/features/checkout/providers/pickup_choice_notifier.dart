import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/checkout/data/quote.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';

/// ASAP, or "Pick a time" with the chosen slot (null only when no slot is free).
/// The slot survives toggling back to ASAP.
class PickupChoice {
  const PickupChoice({this.pickTime = false, this.slot});

  final bool pickTime;
  final DateTime? slot;

  /// What goes to the server: null means ASAP.
  DateTime? get pickupAt => pickTime ? slot : null;

  /// Pick a time, but no slot is free to choose.
  bool get needsSlot => pickTime && slot == null;
}

final pickupChoiceProvider =
    NotifierProvider.autoDispose<PickupChoiceNotifier, PickupChoice>(
      PickupChoiceNotifier.new,
    );

class PickupChoiceNotifier extends Notifier<PickupChoice> {
  @override
  PickupChoice build() {
    // A new quote may have lost the slot (taken, passed) or all slots.
    ref.listen(checkoutQuoteProvider, (_, next) {
      final quote = next.value?.quote;
      if (quote == null) return;
      state = _resolve(state.pickTime && quote.slots.isNotEmpty, quote);
    });
    return const PickupChoice();
  }

  void pickTime(bool value) =>
      state = _resolve(value, ref.read(checkoutQuoteProvider).value?.quote);

  /// Keeps the slot while it is still free; in Pick a time with none left,
  /// takes the first free one, so the wheel never frames an unchosen row.
  PickupChoice _resolve(bool pickTime, Quote? quote) {
    if (quote == null) {
      return PickupChoice(pickTime: pickTime, slot: state.slot);
    }
    final free = [
      for (final s in quote.slots)
        if (s.available) s.pickupAt,
    ];
    final kept = free.contains(state.slot) ? state.slot : null;
    return PickupChoice(
      pickTime: pickTime,
      slot: kept ?? (pickTime && free.isNotEmpty ? free.first : null),
    );
  }

  void select(DateTime slot) =>
      state = PickupChoice(pickTime: true, slot: slot);
}
