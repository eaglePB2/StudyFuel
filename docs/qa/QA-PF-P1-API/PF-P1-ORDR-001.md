---
issue_id: "PF-P1-ORDR-001"
name: No test pins inactive-shop access
type: Wishlist
status: Closed
severity: Low
module: "ORDR"
---
### Nothing tests that a shop with is_active=false can still list, show, advance and hand over its already-paid orders (intended behaviour, see PF-P1-ORDR-011).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test (Should-fix, non-blocking)
> - **Observation:** backend/tests/Feature/Partner/*.php only use mkShop() with is_active true; the only is_active=false shop is in DevDemoOrderTest.php:55 (dev route). backend/app/Http/Controllers/Partner/PartnerOrderController.php:73-79 and backend/app/Http/Middleware/EnsureMerchant.php:16 have no is_active check, so behaviour is correct today.
> - **Root Cause:** A future is_active filter on the shared orders() scope or the middleware would silently strand paid food and no test would fail.
> - **Impact:** Students with paid orders at a deactivated shop could stop being served.
> - **Action Items:**
>   - [ ] `Backend`: Add one Pest test: mkShop(['is_active' => false]) with a paid order; assert list (active), show, advance and handover all return 200.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `backend/tests/Feature/Partner/AdvanceTest.php:65-73` deactivates the shop and asserts list, show, advance and handover all return 200.
> - **Sign-off:** 
