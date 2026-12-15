---
issue_id: "SF-P1-CORE-041"
name: S03 and S04 drivers match the slot picker
type: Verification
status: Closed
module: "CORE"
---
### S03 and S04 follow the real checkout slot flow.
> [!check]  Detailed Verification
> - **Test Case:** Compared `footage_test.dart:227-262` with `checkout_slots_flow_test.dart:62-77` and the app: `checkout_body.dart:150-171` (segment 'ASAP' / 'Pick a time', `SfSlotGrid` only after Pick a time), `checkout_pay_bar.dart:46-51` ('Choose a time' until a slot is chosen, then 'Pickup at HH:mm'; Pay disabled before), `PickupSlots.php`.
> - **Result:** Same finders and order as the slot integration test: Checkout, 'Invoice summary', 'Pick a time', 'Choose a time', a time chip, 'Pickup at ', then 'Pay with PayPal'. `_timeChip()` is the same regex finder as the test and `.at(1)` is a real chip while the grid has two or more slots (server clock before about 23:00; documented as 22:30). Chips are not 'Full' on the footage database (slot capacity default 10, no live slot orders). S04 pre-roll chooses the time outside the take, so Pay is enabled when the take starts. Not run (no emulator).
> - **Conclusion:** Verified statically.
