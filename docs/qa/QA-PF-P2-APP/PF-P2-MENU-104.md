---
issue_id: "PF-P2-MENU-104"
name: setState after await in photo pick
type: Wishlist
status: Closed
severity: Low
module: "MENU"
---
### _pick calls setState after the picker returns without checking mounted.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Lifecycle safety
> - **Observation:** food_form.dart:133-141: await picker, then setState at :136 with no if (!mounted). Android may destroy the activity while the camera is open.
> - **Root Cause:** Missing mounted guard.
> - **Impact:** Possible 'setState() called after dispose()' error after a killed activity; no data loss.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add if (!mounted) return null; after the await.

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** food_form.dart:137 now reads `if (file == null || !mounted) return null;` before the setState at :138.
> - **Sign-off:** 
