---
issue_id: "AF-P1-CORE-110"
name: Invite dark scan is not dark
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The new "invite-dark" axe scan only sets the browser colour scheme, but the invite page has no dark styling, so it repeats the light scan.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality (non-vacuous assertions)
> - **Observation:** af-p1-accounts.spec.ts:455-461 opens the invite link with `colorScheme: 'dark'` and scans it, with no check that the page is dark. backend/resources/views/invite/show.blade.php has no `dark` or `prefers-color-scheme` rule (grep found none), so the scan is identical to the light one. The code comment says "only scan if it follows the stored mode" but nothing checks it. The test title (:414) still says "no serious or critical" while axeScan now fails on all impacts.
> - **Root Cause:** Scan added without a dark-mode assertion, unlike scanScreens (:402 asserts the `dark` class).
> - **Impact:** Low; it reads as dark coverage that does not exist, and costs a page load.
> - **Action Items:**
>   - [ ] `Frontend`: Drop the invite-dark step, or assert the page is dark first. Rename the test title to "no axe violations".
