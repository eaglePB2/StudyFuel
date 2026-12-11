---
issue_id: "PF-P2-MENU-108"
name: List thumbnails decode the full image
type: Wishlist
status: Fixed
severity: Low
module: "MENU"
---
### Image.network in each row decodes the 800 px server image for a 56 dp thumbnail.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Performance
> - **Observation:** menu_food_row.dart:52-59 has no cacheWidth/cacheHeight. The contract serves 800x800 JPEGs (partner-menu-v1.md, Images); the list holds up to 500 rows.
> - **Root Cause:** No decode size set.
> - **Impact:** More memory and jank on a long menu on a low-end phone; correctness is fine.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Set cacheWidth to the thumbnail size times the device pixel ratio.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit 2f06333. menu_food_row.dart:52,61-62 sets cacheWidth/cacheHeight = thumb x devicePixelRatio; test menu_food_row_test.dart 'the thumbnail is decoded at thumbnail size x pixel ratio' (168 at 3x). Fails without the fix (reverted).
> - **Sign-off:** 
