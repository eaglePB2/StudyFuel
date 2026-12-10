---
issue_id: "SF-P5-ORDR-117"
name: Dev advance route undocumented
type: Wishlist
status: Fixed
severity: Medium
module: "ORDR"
---
### advanceOrder calls POST /dev/orders/{code}/advance, but neither the contract nor any backend code in this tree defines that route.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract drift / unverifiable test dependency
> - **Observation:** integration_test/support/advance_order.dart:19-24 cites docs/api/orders-v1.md for the route, its body `{"status": ...}` and the 200/404/422 replies. docs/api/orders-v1.md:98 only documents the artisan command `orders:dev-advance`. A grep of the worktree finds no `dev/orders` route in backend/. orders_flow_test.dart:1-2 says "NOT YET RUN".
> - **Root Cause:** The helper was written against a backend change that is not in this branch and not in the contract.
> - **Impact:** The orders integration flow cannot be run or checked from this branch. If the merged route differs (path, body key, error codes), the test fails at phase 3.
> - **Action Items:**
>   - [ ] `Backend`: Document the dev route (path, body, 200/404 not_found/422 invalid_transition, local/testing only) in docs/api/orders-v1.md, and confirm it is registered only when APP_ENV is local or testing.
>   - [ ] `Frontend`: Run orders_flow_test.dart once the backend is merged and drop the "NOT YET RUN" header.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** docs/api/orders-v1.md:103 now documents `POST /dev/orders/{code}/advance` (body, rules, local/testing only); the route exists at backend/routes/web.php:28 and is called from app/integration_test/support/advance_order.dart:23. No test (docs item).
> - **Sign-off:** 
