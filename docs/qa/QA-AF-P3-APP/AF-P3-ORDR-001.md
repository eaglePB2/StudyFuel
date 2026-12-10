---
issue_id: "AF-P3-ORDR-001"
name: Rate button not guarded on refunded
type: Wishlist
status: Fixed
severity: Medium
module: "ORDR"
---
### The rate button relies only on the server's can_rate, and the test never sets can_rate true, so it proves nothing.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Defence in depth / test quality
> - **Observation:** app/lib/features/orders/order_details_body.dart:180 shows "Rate this item" when `order.canRate && id != null`, with no refunded check. The new test (app/test/features/orders/order_details_screen_test.dart, "refunded: notice ...") expects no "Rate this item", but orderDetailJson sets `can_rate` only when status is collected (app/test/support/orders_fixtures.dart:69), so for refunded it is already false and the assertion passes without the app doing anything.
> - **Root Cause:** The spec says no rate button when refunded; the app trusts the API (which the spec also says sends can_rate false) and the test does not feed the hostile case. The pickup token is tested with a hostile value ('leak'), the rate button is not.
> - **Impact:** If the API ever sends can_rate true for a refunded order, a student could rate from a refunded order. The test would not catch a regression in the app.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add `status != OrderStatus.refunded` to the line 180 condition (or make Order.canRate false for refunded) and pass `'can_rate': true` in the refunded widget test.

> [!check] 2026-12-10 Re-Audit
> - **Status:** Fixed
> - **Resolution:** Commit 818ccfa. order_details_body.dart:193-195 adds the refunded check; test 'per status refunded: notice with date and reason, no QR, no rating' now feeds hostile can_rate:true (order_details_screen_test.dart:110-112). Fails without the fix (reverted).
> - **Sign-off:** 
