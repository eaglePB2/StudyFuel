---
issue_id: "SF-P3-MENU-004"
name: README says no route needs verified
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### backend/README.md still says no route uses the verified middleware, which the new Browse routes contradict.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation accuracy
> - **Observation:** backend/README.md:77 ends the Auth section with "No route needs `verified` yet; ordering (P4) will." while backend/routes/api.php:31 puts auth:sanctum, active and verified on every browse route and README.md:82 says so.
> - **Root Cause:** The Auth section was not revisited when the Browse section was added.
> - **Impact:** Contradictory guidance on which routes enforce email verification.
> - **Action Items:**
>   - [ ] `Backend`: Reword README.md:77 (only browse routes use `verified` today; ordering in P4 will too).
>   - [ ] `Frontend`: None
