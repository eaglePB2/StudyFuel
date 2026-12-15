---
issue_id: "SF-P1-CORE-031"
name: Shortcut debt and coverage gaps
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### Midnight shortcut in place(), the base path is untested, and the command is registered in every environment.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Ponytail debt / test gap
> - **Observation:** `DemoFootage.php:101` carries a `shortcut:` comment: an order placed just after midnight local time can show a collected order on the previous local day. `DemoFootageTest.php:13` states the `base` path (migrate:fresh) is not covered, so the guard-before-wipe order is only checked through non-base states. The command is auto-discovered in all environments while `DemoRefundedOrder` is registered only in local/testing; it uses `env()` outside config (returns null under `config:cache`, so it fails closed).
> - **Root Cause:** Accepted shortcut; migrate:fresh cannot run inside the RefreshDatabase transaction.
> - **Impact:** Minor: a footage frame near midnight, and a guard regression would go unseen.
> - **Action Items:**
>   - [ ] `Backend`: Test that `base` refuses without the flag (it exits before any wipe); register the command only in local/testing like DemoRefundedOrder.
>   - [ ] `Frontend`: None

> [!check] 2026-12-15 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged: the `shortcut:` comment is still at `DemoFootage.php:101` (no new `shortcut:` in the delta), `base` is still untested, and the command is still registered in every environment.
> - **Sign-off:** 
