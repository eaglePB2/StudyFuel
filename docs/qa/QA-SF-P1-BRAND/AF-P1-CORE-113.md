---
issue_id: "AF-P1-CORE-113"
name: README says 8+ contrast, real value is 7.94
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The README claims the AdminFuel link colour is "8+" on Filament dark surfaces; it is 7.94 on the surface the test uses.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Docs accuracy
> - **Observation:** `brand/README.md` table row "AdminFuel panel | primary 400": `#38DAE0` on `#2E2E2E` recomputes to 7.94:1. The test at `BrandingTest.php:41` only requires 4.5, and passes.
> - **Root Cause:** Rounded up by hand.
> - **Impact:** Tiny; the claim is slightly overstated, the AA conclusion stands.
> - **Action Items:**
>   - [ ] `Backend`: `brand/README.md`: write 7.9.
>   - [ ] `Frontend`: None
