---
issue_id: "PF-P3-STOR-104"
name: Shortcut has no upgrade trigger
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### The timer shortcut in partner_store_providers.dart:109-110 names a ceiling but no trigger to revisit it (no-trigger).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** ponytail-debt ledger
> - **Observation:** partner_store_providers.dart:109: 'shortcut: a timer that overslept in the background fires on resume ... no lifecycle observer.' Ledger: 1 PF-P3 marker, 1 with no trigger. Case: Android may delay the Timer for a long time in the background; the chip then shows a stale countdown until the timer fires on resume (it does refetch, so the result is correct, just late). The other two markers in the repo (new_order_alert.dart:35, orders_providers.dart:74) are older and out of this change.
> - **Root Cause:** Comment states the limit but not when to add an AppLifecycleListener.
> - **Impact:** Debt can rot unseen.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a trigger to the comment, e.g. 'add a lifecycle observer if QA sees a stale chip after resume'.
