---
issue_id: "PF-P1-ORDR-101"
name: Silent poll failures hide stale list
type: Wishlist
status: Closed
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

> [!check] 2026-12-02 Re-Audit
> - **Status:** Fixed
> - **Resolution:** paged_notifier.dart:107-113 poll() catch now records `error` via copyWith while status stays `loaded` and the rows are kept, guarded by `_current(gen)` and `status == loaded` (a poll failing during loadMore or after a refresh is dropped). A good poll builds a new PagedState (:101), clearing the error. new_order_alert.dart:77 ignores states with an error, so the baseline survives and an order arriving while offline alerts once on recovery. Student lists are unaffected: paged_list_view.dart:44 shows the error view only for status `error`, the footer (:107) only for `loadMoreError`; loadMore (:118) needs only `loaded`; refresh() already produced loaded+error before this change; `_fetchMore` clears the error. Tests: merchant_orders_screen_test.dart (banner over last good list, cleared on next success, no alert for seen order, one alert on recovery) and orders_providers_test.dart (poll failure records error, next poll clears). flutter analyze: no issues; flutter test: 1169 passed, 0 failed.
> - **Sign-off:** 
