---
issue_id: "SF-P5-ORDR-104"
name: Rating edit has no Cancel
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### Tapping Edit on a saved rating opens the form with no way back except saving.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** order_item_rating_line.dart:58-66 _edit sets _editing true; the form (lines 94-125) has only Save rating.
> - **Root Cause:** No cancel action in the editing state.
> - **Impact:** A mistaken Edit tap forces a re-save, which costs a request against the 20/min throttle.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a text Cancel button when _saved != null that sets _editing false and clears _error.
