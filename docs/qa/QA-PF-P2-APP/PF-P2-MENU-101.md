---
issue_id: "PF-P2-MENU-101"
name: Switch rollback corrupts counts
type: Bug
status: Closed
severity: Medium
module: "MENU"
---
### A refresh that lands while a switch request is in flight makes the optimistic flip and its rollback disagree with the server, so chip counts drift and the switch jumps.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Stale-state race (list refresh vs optimistic update)
> - **Observation:** partner_menu_providers.dart:300-329 (toggle) and :266-283 (refresh). toggle flips the row and the counts at once and marks the id busy, but nothing stops refresh() (pull-to-refresh, return from the form, a filter or search change) from running while the PATCH is in flight. refresh() replaces items and counts with the server answer, which still has the old is_active. Two results follow. (1) The row's switch jumps back to its old value while it is busy, then changes again when the PATCH returns. (2) If the PATCH then fails, the catch block (:317-320) calls counts.flipped(toOn: !toOn) on the counts that the refresh just wrote. Those counts never held the optimistic flip, so the rollback moves them one step the wrong way: On menu and Off menu are each off by one. Only a 404 triggers a refresh afterwards (:321), so the wrong chip counts stay until the next refresh.
> - **Evidence:** Reproduce in the style of menu_list_test.dart:194-257: pump the menu with onUpdate held by a Completer that later throws ApiNetworkException; tap food-switch-1; pull down to refresh while the gate is closed; complete the gate. Expected chips On menu 3 / Off menu 1 (server truth); by the code path the result is On menu 4 / Off menu 0. No existing test runs a refresh during a flight. Found by reading the code; no new test was added in this audit.
> - **Root Cause:** The rollback restores counts by arithmetic (flipped) on whatever the counts are at that moment, not from a snapshot taken before the flip, and refresh() ignores the busy set.
> - **Impact:** A stall that pulls to refresh, or returns from a form, within about a second of a switch tap and then loses the connection sees wrong chip counts and a flickering switch. No data is lost and the next refresh repairs it, so Medium.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Snapshot items and counts before the flip and restore from the snapshot (or re-run refresh() in the catch path for every error, not only 404). Optionally make refresh() keep the optimistic value of busy ids. Add a test with a refresh during the flight.

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** partner_menu_providers.dart:116 takes a snapshot of the counts before the flip. Success (:125-128) and failure (:135) set counts from that snapshot instead of flipping whatever the counts are now. A refresh() follows both outcomes (:129, :136), so the list ends on server truth. refresh() returns if the notifier is gone (:76, :81, :90). Test "refresh mid-PATCH then PATCH fails" (menu_list_test.dart:257) holds the PATCH, refreshes mid-flight (server truth On 3 / Off 1), then fails the PATCH and expects On 3 / Off 1 and the switch on. On the old code the rollback flipped the refreshed counts to On 4 / Off 0, so it fails there. Test "refresh mid-PATCH then PATCH succeeds" (:277) expects On 2 / Off 2 and the switch off; the old success path left the refreshed On 3 / Off 1, so it fails there too. Both pass now. Residual (not logged): two different foods toggled at once restore counts from their own snapshots, so the chips can be one step off for a moment until the trailing refresh lands.
> - **Sign-off:** 
