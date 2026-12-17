---
issue_id: "QA-SF-P7-WHEEL-01"
name: Wheel rests on full slot after refresh
type: Bug
status: Closed
severity: Medium
module: "SLOT"
---
### When the slot list refreshes while the wheel is open and nothing is chosen, the wheel can stay centred on a full time.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Logic, state sync (SfSlotWheel, checkout "Pick a time")
> - **Observation:** `_centre` is set once in `initState` (`sf_slot_wheel.dart:43-44`, first available row). After that only a change of `selected` is handled (`didUpdateWidget`, `sf_slot_wheel.dart:49-55`); a changed `options` list is ignored. Real path: the student had chosen 12:30, the quote refreshes (for example the `slot_unavailable at capture` flow in `pickup_slots_test.dart`), `PickupChoiceNotifier` clears the slot because it is full or passed (`pickup_choice_notifier.dart:28-35`), so `selected` goes to null and the wheel stays centred on the old index, which may now be a full time (or a different time, when passed slots were dropped from the front of the list). The outlined centre box then frames a "Full" row.
> - **Evidence:** Temporary widget test (written, run, then deleted; not left in the repo): pump `SfSlotWheel` with `[open, open, open]`, `selected: null`; rebuild with `[full, open, open]`, `selected: null`; settle. Result: `FixedExtentScrollController.selectedItem == 0`, i.e. centred on the full row. Same result when the list goes from empty to `[full, open, open]` (controller built with item 0, `sf_slot_wheel.dart:45`). Not visual-captured (no emulator).
> - **Root Cause:** Snap-to-available only runs after a drag (`_onScroll`, `sf_slot_wheel.dart:115-125`) and for the initial position; nothing re-seeks when `options` change.
> - **Impact:** Breaks the requirement "the wheel never settles on a full slot". Medium: Pay stays disabled with "Choose a time", and the student can scroll or tap, but the resting state looks like a valid focus on a full time. Test `sf_slot_wheel_test.dart` has no case for a changed options list, so this is unguarded.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: In `didUpdateWidget` (`sf_slot_wheel.dart:49`), when `options` changed and `selected` is null (or the centre row is not available), move the wheel to `_nearest(_centre.clamp(0, length-1))` with `_scrollTo` and do not commit. Add widget tests: centred slot becomes full; empty list becomes non-empty with first row full; list shrinks.


> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `sf_slot_wheel.dart:49-68` `didUpdateWidget` now detects changed options (`_sameOptions`, `:70-74`), resets `_reported`, and jumps to the target in a post-frame callback guarded by `mounted && hasClients` (`:62-64`), so it is safe after dispose, with an empty-then-filled list (no clients, skipped; the new list attaches at the controller's initial item and is then jumped) and with a single client. The jump runs outside build, so no setState-in-build. Nothing is committed on re-seek. Five new re-seek tests (`sf_slot_wheel_test.dart:181-225`) pass. Residual, not a bug: a drag in progress while options change is ended by the jump and may commit the nearest available row via `_onScroll` (`:134-144`); rare and the row is always available.
> - **Sign-off:** 
