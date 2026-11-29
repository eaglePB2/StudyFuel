---
issue_id: "SF-P3-CORE-103"
name: Bare /foods and /merchants have no route
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### A student opening the bare /foods or /merchants link gets the router error page.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Routing edge case
> - **Observation:** app/lib/core/router/redirect.dart:9-13 treats /foods and /merchants as student area (location == prefix), but app/lib/core/router/app_router.dart only defines /foods/:id and /merchants/:id. Also a deep-linked detail page has nothing under it, so system Back leaves the app while the app-bar Back goes to Menu (browse_back_button.dart:11).
> - **Root Cause:** Prefix helper matches the bare prefix; no fallback route.
> - **Impact:** Rare (needs a hand-typed or stale link) but shows an unstyled error screen.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Redirect the bare prefixes to the Menu; optionally make Back on a deep-linked page go to Menu without PopScope (it would break predictive Back).
