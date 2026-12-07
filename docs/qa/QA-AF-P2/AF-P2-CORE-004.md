---
issue_id: "AF-P2-CORE-004"
name: Hidden food can still be paid
type: Wishlist
status: Open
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
