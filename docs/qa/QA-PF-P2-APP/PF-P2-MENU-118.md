---
issue_id: "PF-P2-MENU-118"
name: Pull-to-refresh tests do not guard fix
type: Wishlist
status: Closed
severity: Medium
module: "MENU"
---
### The pull-to-refresh tests passed without the explicit physics line; this was a false positive, closed with no action.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality (false positive)
> - **Observation:** With merchant_menu_screen.dart reverted to HEAD, the two tests at menu_list_test.dart:67-87 still passed.
> - **Root Cause:** The code-worker showed that a ListView with no controller under the Scaffold is the primary scrollable and already defaults to AlwaysScrollableScrollPhysics, so the explicit physics is a no-op. With both physics lines removed the list call count still goes 1 to 2 via RefreshIndicatorState._show then PartnerMenuNotifier.refresh. The tests cannot fail without the line because the behaviour does not depend on it.
> - **Impact:** None. The explicit physics is harmless insurance.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: None

> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed (closed, no action: premise was a false positive)
> - **Resolution:** Tests were tightened (app/test/features/merchant_menu/menu_list_test.dart:67-87: wait for the initial load with pumpMore, fling 300 px inside the list, assert exactly +1 list call). They are real regression guards of pull-to-refresh on short and empty lists. `flutter test --no-pub test/features/merchant_menu`: 98 passed, 0 failed.
> - **Sign-off:** 
