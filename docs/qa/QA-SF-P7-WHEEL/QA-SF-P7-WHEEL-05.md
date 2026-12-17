---
issue_id: "QA-SF-P7-WHEEL-05"
name: Checkout integration, widgetbook, cleanup
type: Verification
status: Closed
module: "SLOT"
---
### Checkout uses the wheel with the same selection and pay-bar behaviour, and every SfSlotGrid/SfSlotTile reference is gone.
> [!check]  Detailed Verification
> - **Test Case:** `checkout_body.dart:163-175` passes `selected` (index of `choice.slot`, null if none) and `select(quote.slots[i].pickupAt)`; pay bar untouched (no diff in `checkout_pay_bar.dart`). `pickup_slots_test.dart` updated (wheel shown, nothing preselected, Pay disabled with "Choose a time", every-full case, ASAP). Grep for `SfSlotGrid|SfSlotTile` in `app/lib`, `app/test`, `app/widgetbook/lib`, `app/integration_test` returns nothing (only the historical `docs/design/sf-p7-slot-picker-brief.md`). Widgetbook has Normal, Some Full, All Full, One Slot, Large Text Scale; light/dark/partner themes come from the catalogue theme list. Integration tests only swap the finder type (`checkout_slots_flow_test.dart`, `footage_test.dart`); not run (no emulator), so the `_timeChip` finder only finds the 5 visible rows by design, which the flow tests tap one at a time.
> - **Result:** Pass for unit and widget level; integration not run.
> - **Conclusion:** Integration is consistent. The server owns "passed slots not offered" (`PickupChoiceNotifier` drops a passed or full chosen slot), not the wheel.
