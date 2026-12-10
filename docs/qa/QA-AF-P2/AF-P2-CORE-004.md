---
issue_id: "AF-P2-CORE-004"
name: Hidden food can still be paid
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### Capture re-checks only stock, so a food hidden after the order was created can still be paid for.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Correctness gap at the edge of the spec
> - **Observation:** Checkout OrderController.php:111-114 locks the foods and calls `CheckoutQuoter::stockProblem`, which checks stock only. The quote at order creation uses visibleToStudents, but an admin hide (or shop hide, or partner switching off) during the up to order_ttl_minutes window between create and capture does not stop payment. Pre-existing for is_active, now reachable by admin moderation. The spec only requires the quoter, so not a Bug.
> - **Root Cause:** Capture trusts the visibility check made at order creation.
> - **Impact:** A student can pay for a food an admin just hid for a house-rule reason; the partner then has an order for it.
> - **Action Items:**
>   - [ ] `Backend`: At capture, load the foods with `Food::visibleToStudents()` semantics (withTrashed lock query plus the scope check) and fail the order with the existing out-of-stock/unavailable error; add a test.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by c9ad6eb, corrected by 4cac742 (the visibility check must use `withTrashed()` so a partner-deleted food still captures; found by the full suite). `backend/app/Http/Controllers/Checkout/OrderController.php:110-118` re-checks `Food::visibleToStudents()` under the order and food locks, before `$gateway->capture()`; on failure the order is set to failed, `out_of_stock` is returned, nothing is captured and nothing restocked. Proof: `Checkout/CaptureOrderTest.php::refuses to capture a food hidden or a shop unlisted after the order was created` (datasets food hidden, food off menu, shop unlisted; asserts captureCalls 0, order failed, payment still created, stock unchanged). Without the fix the capture returns 200, so the test fails. A soft-deleted food is also refused (default SoftDeletes scope in the visible query), untested. The error text says 'out of stock' for a hidden item (existing error code, as the spec allowed).
> - **Sign-off:** 
