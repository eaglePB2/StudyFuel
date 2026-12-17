---
issue_id: "PF-P1-ORDR-001"
name: Dead assignment in pill test
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The first merchant pill test sets `rows = true` at the end but never reads it, so the History-with-data case is not covered.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** `merchant_orders_screen_test.dart` (group 'scope pill and loading', first test) declares `var rows` and assigns `rows = true` after the last assertion; the gate is already complete so it has no effect.
> - **Root Cause:** Leftover from a planned History-with-rows step.
> - **Impact:** Misleading code; the History tab with items is not asserted for pill position.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Remove `rows`, or add a History-with-rows assertion before it.
