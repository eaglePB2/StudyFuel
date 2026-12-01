---
issue_id: "SF-P5-ORDR-106"
name: Switching segment discards loaded list
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### Switching Active to History and back drops the list and shows the skeleton again.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Performance / UX
> - **Observation:** ordersListProvider is autoDispose and only the selected scope is watched (orders_screen.dart:61,97), so the other scope is disposed and rebuilt on return.
> - **Root Cause:** autoDispose family keyed by scope.
> - **Impact:** Extra request and loading flash on each switch.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Keep both scopes alive while the screen is mounted and show the selected one.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 
