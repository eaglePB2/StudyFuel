---
issue_id: "SF-P7-SLOT-014"
name: Flutter checkout state and widgets
type: Verification
status: Closed
module: "SLOT"
---
### Flutter checkout state and widgets behaves as the contract says.
> [!check]  Detailed Verification
> - **Test Case:** Slot cleared on re-quote, banners, no client sort, one widget per file, tokens.
> - **Result:** pickup_choice_notifier.dart:21-34 clears a slot the new quote drops; slot_unavailable at create (fresh quote) and capture (not charged, refresh) show the Pickup banner (payment_notifier.dart:110,127-139,162); no sort in checkout/orders/merchant_orders; SfSlotGrid, SfSlotTile, SfSlotOption one per file, const constructors, theme and Sf tokens only, tiles minHeight 48. Widgetbook entry with six states. Caller's runs: flutter analyze 0, flutter test 1633 passed.
> - **Conclusion:** Correct.
