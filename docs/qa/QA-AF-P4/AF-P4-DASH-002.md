---
issue_id: "AF-P4-DASH-002"
name: Stalls table is unpaginated
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### StallsTable shows every shop at once (shortcut: comment).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Debt (ponytail-debt)
> - **Observation:** backend/app/Filament/Widgets/StallsTable.php:69 sets paginated(false) with a shortcut: comment naming the limit (a few hundred shops) and the upgrade (paginate). The ledger also lists backend/app/Filament/Support/AccountActions.php:117 (CSV rows in memory, switch to cursor() past ~50k rows), which this diff only touched; both name a limit and a trigger, none is no-trigger.
> - **Root Cause:** Campus-sized data, deliberate.
> - **Impact:** None at campus scale; the sort and share maths are computed per request over all rows.
> - **Action Items:**
>   - [ ] `Backend`: None now. Revisit when shops pass a few hundred.
>   - [ ] `Frontend`: None.
