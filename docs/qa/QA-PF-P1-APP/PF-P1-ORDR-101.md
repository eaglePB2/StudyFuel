---
issue_id: "PF-P1-ORDR-101"
name: Silent poll failures hide stale list
type: Wishlist
status: Open
severity: Medium
module: "ORDR"
---
### A failed 15 s poll is swallowed, so the cook is never told the list is stale and new-order alerts silently stop.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Resilience / offline feedback
> - **Observation:** paged_notifier.dart:107-109 (poll catch, shortcut comment) leaves the state unchanged; merchant_orders_screen.dart:122 shows the 'Offline, retrying' banner only when state.error is set, which only refresh() sets. Design brief section 5 asks for a thin offline banner when a poll fails.
> - **Root Cause:** The shared PagedNotifier.poll() was written for the student lists; the stall screen reuses it unchanged.
> - **Impact:** Wi-Fi drops at the stall: cards stay on screen looking current, no alert plays, and a paid order can be missed until the connection returns.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Let poll() record the error (or a poll-failure flag) so the existing banner shows; clear it on the next good poll. Add a screen test.
