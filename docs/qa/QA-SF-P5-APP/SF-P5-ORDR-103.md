---
issue_id: "SF-P5-ORDR-103"
name: Poll failures are silent
type: Wishlist
status: Fixed
severity: Low
module: "ORDR"
---
### shortcut: poll failures on the order page are swallowed with no stale indicator.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Shortcut debt (ponytail-debt)
> - **Observation:** orders_providers.dart:67 'shortcut: poll failures are silent, add a stale banner if QA wants one'. On a dropped connection the page keeps an old status and a live QR with no hint. The list poll (paged_notifier.dart:73-77) records an error that the list never shows.
> - **Root Cause:** Deliberate shortcut; the limit is stated.
> - **Impact:** A student may trust a 'Preparing' status that is minutes old. Acceptable for P5.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Show a small 'Could not refresh, retrying' banner after a failed poll, cleared on success. Then delete the shortcut comment.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit fe76cc3. orders_providers.dart:50-61,79-93 orderStaleProvider set on poll failure and cleared on success, shown at order_details_body.dart:74-80; list cue at orders_screen.dart:97-109. Tests order_details_screen_test.dart 'a failed poll keeps the order on screen' (banner appears, clears) and orders_screen_test.dart 'a failed poll shows the offline cue; a good poll clears it'. Detail test fails without the banner (reverted).
> - **Sign-off:** 
