---
issue_id: "SF-P7-SLOT-008"
name: Pickup choice lost when the quote errors
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### Likely (code reading, not run): a failed refresh swaps the checkout body for the error view and the auto-disposed pickup choice resets to ASAP.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** State handling
> - **Observation:** pickup_choice_notifier.dart:16 `autoDispose`; checkout_screen.dart shows the error view when the quote is an error, unmounting the only listeners.
> - **Root Cause:** Selection lives only while the body is mounted.
> - **Impact:** Student returns to ASAP after retry; pay bar still states `ASAP`, so no wrong charge.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Keep the provider alive while checkout is open.
