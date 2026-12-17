---
issue_id: "QA-SF-P7-WHEEL-06"
name: Pick a time framed but unselected slot
type: Bug
status: Closed
severity: Medium
module: "SLOT"
---
### Switching checkout to "Pick a time" framed the first free slot without selecting it, so the footer said "Choose a time" and Pay stayed disabled.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Logic, state sync (`PickupChoiceNotifier` versus `SfSlotWheel`)
> - **Observation:** The wheel seeds its centre on `selected ?? first available row` (`sf_slot_wheel.dart:43-44`, `:55`), but the notifier left `slot` null until a tap (`PickupChoice.needsSlot`), so the outlined centre box framed a row that was not chosen. The student saw a highlighted time with a disabled Pay button.
> - **Evidence:** Reproduced by the original expectations in `app/test/features/checkout/pickup_slots_test.dart` ("nothing preselected; pay waits"), which asserted exactly this state. No screenshot (no emulator, Flutter screen).
> - **Root Cause:** The wheel's visual default and the notifier's default selection disagreed.
> - **Impact:** Extra tap for every student, and a misleading frame. Medium: Pay is blocked with a hint, never a wrong order.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Make the notifier choose the slot the wheel frames (done, see callout).


> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `pickup_choice_notifier.dart:37-55` adds `_resolve`, used by `pickTime()` (`:37-38`) and the quote listener (`:29-33`). It keeps the current slot while still free, else takes the first free slot when in Pick a time, else null. Checked: (a) the wheel's re-seek target `selected ?? first available` (`sf_slot_wheel.dart:44`, `:55`) equals the notifier's pick, because `checkout_body.dart:114` maps `choice.slot` to its index in `quote.slots` and the notifier picks the first `available` entry of the same list; so no framed-but-unselected row after open, refresh, or ASAP and Pick toggles. (b) `needsSlot` (`:17`) is now true only for Pick a time with no free slot (wheel falls back to index 0, Pay disabled with "Choose a time", `checkout_pay_bar.dart:47-62`), or while the quote is still loading, when the listener fills it in on arrival (`:30-32`). (c) Order creation sends `pickupChoiceProvider.pickupAt` (`payment_notifier.dart:108`), the chosen slot, or null for ASAP. (d) No state loop: the listener writes only this notifier's state and watches the quote provider, which it never writes; `_resolve` is idempotent. (e) The slot survives toggling to ASAP and back while still free. Tests: `pickup_slots_test.dart` (first free slot selected and Pay enabled, first slot full, re-quote with no choice, re-quote dropping the chosen slot) pass in my targeted run (core components, cart, shell and pickup tests: 438 passed). Integration tests `checkout_slots_flow_test.dart` and `demo/footage_test.dart` were edited but not run (no emulator). Residual: see QA-SF-P7-WHEEL-07.
> - **Sign-off:** 
