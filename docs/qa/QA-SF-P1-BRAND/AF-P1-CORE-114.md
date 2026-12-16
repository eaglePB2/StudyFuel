---
issue_id: "AF-P1-CORE-114"
name: Unused studyfuel-mark-dark.svg left in backend/public/brand
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The panel no longer uses `/brand/studyfuel-mark-dark.svg`; the file remains. Note only.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Dead file
> - **Observation:** `AdminPanelProvider.php` dropped `darkModeBrandLogo`; grep finds no other reference to `studyfuel-mark-dark.svg` in backend app, views, tests or e2e. `studyfuel-mark.svg` is still used by `resources/views/invite/layout.blade.php:8,30`, so it must stay.
> - **Root Cause:** Left over from the previous branding.
> - **Impact:** 2.4 KB of dead asset.
> - **Action Items:**
>   - [ ] `Backend`: Delete `backend/public/brand/studyfuel-mark-dark.svg` when the PO agrees to file removal.
>   - [ ] `Frontend`: None
