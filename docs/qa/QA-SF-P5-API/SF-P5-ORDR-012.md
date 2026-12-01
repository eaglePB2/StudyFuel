---
issue_id: "SF-P5-ORDR-012"
name: advanceTo lost its docblock
type: Wishlist
status: Open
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
