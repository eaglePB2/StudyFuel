import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyfuel/features/checkout/providers/checkout_quote_notifier.dart';

/// ASAP, or "Pick a time" with the chosen slot (null until one is tapped).
/// The slot survives toggling back to ASAP.
class PickupChoice {
  const PickupChoice({this.pickTime = false, this.slot});

  final bool pickTime;
  final DateTime? slot;

  /// What goes to the server: null means ASAP.
  DateTime? get pickupAt => pickTime ? slot : null;

  /// The student still has to tap a time.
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
      final slot = state.slot;
      final stillFree =
          slot != null &&
          quote.slots.any((s) => s.available && s.pickupAt == slot);
      state = PickupChoice(
        pickTime: state.pickTime && quote.slots.isNotEmpty,
        slot: stillFree ? slot : null,
      );
    });
    return const PickupChoice();
  }

  void pickTime(bool value) =>
      state = PickupChoice(pickTime: value, slot: state.slot);

  void select(DateTime slot) =>
      state = PickupChoice(pickTime: true, slot: slot);
}
