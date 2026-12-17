---
issue_id: "QA-SF-P7-WHEEL-03"
name: Full slots visible, disabled, never chosen
type: Verification
status: Closed
module: "SLOT"
---
### Full times stay on the wheel, read "Full", cannot be tapped, and a drag onto one snaps to the nearest available time.
> [!check]  Detailed Verification
> - **Test Case:** `sf_slot_wheel_test.dart`: "a full row says Full and tapping it does nothing", "dragging onto a full row settles on an available one" (tie goes to the later time, `_nearest` `sf_slot_wheel.dart:87-94`), "all full: nothing is ever reported". Read `_nearest`, `_onScroll`: a drag that did not move the wheel (`moved` false) reports nothing; a fling past either end is clamped by `FixedExtentScrollPhysics` and then snapped by the same path.
> - **Result:** Pass (targeted run: 57 passed across sf_slot_wheel, pickup_slots, checkout_screen, cart_screen tests).
> - **Conclusion:** Meets the full-slot, snap, tie and no-movement requirements for drag and tap input. The refresh case is bug 01.
