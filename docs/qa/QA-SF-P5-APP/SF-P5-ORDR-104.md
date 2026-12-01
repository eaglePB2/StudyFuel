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


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. order_item_rating_line.dart (this delta) adds item-named semantics, announcement and focus to Edit, but the editing branch still has only Save (line 139-147) and no Cancel.
> - **Sign-off:** 
