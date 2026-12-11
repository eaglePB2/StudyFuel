---
issue_id: "SF-P5-ORDR-012"
name: advanceTo lost its docblock
type: Wishlist
status: Closed
severity: Low
module: "ORDR"
---
### The advanceTo() docblock now sits above advanceByCode(), leaving two stacked docblocks and an undocumented advanceTo().
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Readability
> - **Observation:** backend/app/Models/Order.php:49-53 is the advanceTo() description ("Moves forward along paid -> ..., Callers lock the row first") followed directly by the advanceByCode() docblock at line 54; advanceTo() at line 68 has none.
> - **Root Cause:** New method inserted between a docblock and its method.
> - **Impact:** Low: misleading comments only.
> - **Action Items:**
>   - [ ] `Backend`: Move the first docblock back above advanceTo().
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `backend/app/Models/Order.php:76-80`: the 'Moves forward along paid -> ...' docblock sits above `advanceTo()` again.
> - **Sign-off:** 
