---
issue_id: "SF-P4-CHKO-009"
name: Concurrent creates can leave two pending
type: Wishlist
status: Closed
severity: Low
module: "CHKO"
---
### Two simultaneous POST /orders by one student can both stay pending_payment, because nothing serialises per user.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Concurrency
> - **Observation:** backend/app/Http/Controllers/Checkout/OrderController.php:39-41 cancels the student's other pending orders with a bulk update, but a parallel transaction does not see the other's uncommitted insert. No test covers concurrency; the only brake is the 10/min throttle.
> - **Root Cause:** No per-user lock (for example lockForUpdate on the users row first).
> - **Impact:** Student may hold two payable orders; stock is only checked at capture, so no overselling.
> - **Action Items:**
>   - [ ] `Backend`: Optionally lock the user row at the start of store.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** 25e633b: OrderController.php:44 locks the student row inside the transaction before the pending-orders update (line 45-47, still `uncaptured()`); CreateOrderTest.php:174-189; docs/api/checkout-v1.md:25. Follow-up (lock held during the PayPal call, test does not pin the lock position) logged as QA-SF-P1-SWEEP3-P09. QA report: QA-SF-P1-SWEEP3-P03.
> - **Sign-off:** 
