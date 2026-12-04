---
issue_id: "AF-P1-CORE-009"
name: Debt: CSV export loads all rows
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### shortcut: CSV export loads all filtered rows in memory (ponytail-debt).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Logged shortcut
> - **Observation:** AccountActions.php:116 loads `get()` before streaming.
> - **Root Cause:** Declared limit about 50k rows.
> - **Impact:** Fine at campus scale; fails past the limit.
> - **Action Items:**
>   - [ ] `Backend`: Switch to cursor() / chunked streaming when the limit is near.
>   - [ ] `Frontend`: None
