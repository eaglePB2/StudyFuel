---
issue_id: "AF-P1-CORE-112"
name: BrandingTest background check matches one spelling
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The no-background assertion only looks for `<rect fill="#fff`.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test strength
> - **Observation:** `backend/tests/Feature/Admin/BrandingTest.php:32` asserts `not->toContain('<rect fill="#fff')`. A rect written as `<rect width=.. fill="#FFFFFF"/>` or `<rect x=..` passes. The shipped SVGs contain no `<rect` at all (I checked).
> - **Root Cause:** Narrow string match.
> - **Impact:** A future re-trace that adds a white backdrop would not fail the test.
> - **Action Items:**
>   - [ ] `Backend`: `BrandingTest.php:32`: assert `not->toContain('<rect')`.
>   - [ ] `Frontend`: None
