---
issue_id: "QA-SF-P7-WHEEL-08"
name: Slot auto-pick and snackbar fixes hold
type: Verification
status: Closed
module: "SLOT"
---
### The slot auto-selection and the snackbar expiry behave as designed across toggles, refreshes and tab switches.
> [!check]  Detailed Verification
> - **Test Case:** Read `pickup_choice_notifier.dart`, `checkout_body.dart:111-174`, `checkout_pay_bar.dart:40-66`, `payment_notifier.dart:108`, `sf_slot_wheel.dart:39-68`, `add_to_cart_bar.dart:78-90`, `student_shell.dart:23-31`. Ran `pickup_slots_test.dart`, `add_to_cart_bar_test.dart`, `student_shell_test.dart` and `test/core/components`: 438 passed, 0 failed.
> - **Result:** Pass. ASAP to Pick selects first free (or keeps a still-free slot); Pay enabled with "Pickup at ..."; all full gives null slot, Pay disabled; quote loading is filled by the listener on arrival; listener only writes its own state (no loop); order sends `pickupAt`. Snackbar expires after 4 s, close icon dismisses it, tab switch clears it, "View cart" unaffected.
> - **Conclusion:** Integration tests (`checkout_slots_flow_test.dart`, `demo/footage_test.dart`) are edited but not run (no emulator); the parent runs the full suite.
