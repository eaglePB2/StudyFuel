---
issue_id: "QA-SF-P4-01"
name: Charged order can still be cancelled
type: Bug
status: Open
severity: Medium
module: "CHKO"
---
### An order whose payment is already captured (step 2 committed, step 3 not) can be expired or cancelled by GET /orders/{id}, POST /orders/{id}/cancel or a new POST /orders, after which the capture retry answers 422 order_expired or order_not_payable and the student stays charged.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Money / data consistency (residual of SF-P4-CHKO-002)
> - **Observation:** The fix saves `capture_id` in its own commit (`backend/app/Http/Controllers/Checkout/OrderController.php:148-149`) and the retry skips the expiry check only inside `capture()` (`:105-108`). The other three writers ignore `payment.capture_id`: `Order::expireIfDue()` (`backend/app/Models/Order.php:99-103`, called from `show()` `OrderController.php:94` and `cancel()` `:172`), `cancel()` itself (`:174-175` sets Cancelled), and `store()` (`:43-44`, expires or cancels all the student's pending orders). If step 3 fails after step 2 (the very case CHKO-002 is about), any of these moves the order to expired/cancelled, and the retry then returns at `:114` (`order_expired` "Place a new order") or `order_not_payable`. Not reproduced by a run: read from code; `CaptureOrderTest.php` "finishes a captured payment even after the order passed its expiry" calls capture directly and never GETs or cancels in between.
> - **Evidence:** None visual. Reproduction: in `CaptureOrderTest.php` after `failNextPaidCommit()` + the first 500, call `GET /api/v1/orders/{id}` after the expiry time (or `POST .../cancel`), then retry capture: expected 200 paid, actual 422 `order_expired` / `order_not_payable`.
> - **Root Cause:** "A charged order never expires" is enforced in one of four places that move a pending order out of pending_payment.
> - **Impact:** Charged student, order lost, told to place a new order. Needs a failure between two adjacent commits plus a poll, cancel tap or new order afterwards, so it is rare, but it is the exact money-loss rule of the fix.
> - **Action Items:**
>   - [ ] `Backend`: Make `expireIfDue()`, `cancel()` and the bulk updates in `store()` skip orders whose payment has a `capture_id`; let `capture()` finish an Expired/Cancelled order that has one. Add the GET/cancel-between test.
>   - [ ] `Frontend`: None
