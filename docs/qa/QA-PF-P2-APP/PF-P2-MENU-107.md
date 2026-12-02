---
issue_id: "PF-P2-MENU-107"
name: Real add/edit routes have no test
type: Wishlist
status: Open
severity: Low
module: "MENU"
---
### Tests use their own router, so the production routes and the merchant-only guard for the form pages are not exercised.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Missing test
> - **Observation:** test/support/partner_menu_harness.dart:229-233 builds its own routes. merchant_shell_test.dart only checks the Menu tab. app_router.dart:158-166 and routes.dart:51-53 were verified by reading only (MENU-115).
> - **Root Cause:** The harness duplicates the route table.
> - **Impact:** A route typo or a changed redirect would not fail a unit test.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a test that pumps the real routerProvider as a merchant and pushes merchantMenuAdd and merchantMenuEdit(1), and one that a student is redirected away from them.
