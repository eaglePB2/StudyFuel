---
issue_id: "PF-P4-DASH-001"
name: No test for deactivated shop
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### The contract says a deactivated shop still sees its own sales, but no test pins it.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test (contract clause)
> - **Observation:** Nothing in PartnerSales.php or PartnerDashboardController.php reads merchants.is_active, so the behaviour is correct today; DashboardTest.php has no case with is_active=false.
> - **Root Cause:** A future refactor that reuses the browse scope (active shops only) would silently hide sales.
> - **Impact:** A deactivated shop would lose its dashboard with no failing test.
> - **Action Items:**
>   - [ ] `Backend`: Add one Pest case in backend/tests/Feature/Partner/DashboardTest.php: shop is_active=false with a sale today, assert 200 and orders.current 1 on dashboard, export and reviews.
>   - [ ] `Frontend`: None
