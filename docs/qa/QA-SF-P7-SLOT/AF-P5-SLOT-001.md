---
issue_id: "AF-P5-SLOT-001"
name: Axe not re-run on the new Pickup column
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### Orders list and view have strict axe coverage but it was not re-run for the added column and entry.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility coverage
> - **Observation:** e2e/admin/af-p3-orders.spec.ts:324-351 scans list, view and modal in light and dark. No e2e axe results were supplied and the p7 app container was reported unhealthy, so I did not run it. Added code is a plain Filament TextColumn/TextEntry (OrderResource.php:84,130).
> - **Root Cause:** Not executed in this audit.
> - **Impact:** Low risk.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Run `-g axe` on af-p3-orders.spec.ts before release.
