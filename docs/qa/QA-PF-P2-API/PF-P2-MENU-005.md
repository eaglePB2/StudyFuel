---
issue_id: "PF-P2-MENU-005"
name: Write throttle is one shared bucket
type: Wishlist
status: Closed
severity: Low
module: "MENU"
---
### POST, PATCH and DELETE share one 60/min bucket, while the contract lists 60/min on each.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract wording (Should-fix, non-blocking)
> - **Observation:** AppServiceProvider.php partner-menu-write is attached to all three routes (routes/api.php:70,72,73). MenuAccessTest.php 'throttles creates, patches and deletes together' pins the shared behaviour.
> - **Root Cause:** A named limiter keyed by user id is one counter across routes.
> - **Impact:** A stall bulk-toggling switches can hit 429 sooner than a per-route reading suggests.
> - **Action Items:**
>   - [ ] `Backend`: State 'shared' in docs/api/partner-menu-v1.md, or key the limiter per route.
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed (decision)
> - **Resolution:** Manager decision: the shared 60/min write bucket is accepted as designed. Intent is documented at AppServiceProvider.php:48 ("One bucket on purpose") and pinned by MenuAccessTest 'throttles creates, patches and deletes together'. Closed as a decision, not a code change; the contract doc wording was not re-checked as part of this pass.
> - **Sign-off:** 
