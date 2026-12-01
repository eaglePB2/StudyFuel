---
issue_id: "SF-P4-CHKO-012"
name: Create order behaviour
type: Verification
status: Closed
module: "CHKO"
---
### POST /orders creates the order, items, payment and urls in one transaction.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/CreateOrderTest.php (exact 201 payload, request-host urls from 10.0.2.2, stock untouched, copied name/price, other pending orders cancelled but not paid or foreign ones, overdue pending saved as expired, 5 cart_invalid cases leave the other pending order untouched, 404, 422, 502 saves nothing); OrderController.php:33-75 read.
> - **Result:** 201 payload equals the contract; cart_invalid carries the quote; a gateway exception rolls back the cancelling of other orders and returns the exact 502 body; code uses the SF-XXXXXX alphabet; money is integer sen.
> - **Conclusion:** Meets docs/api/checkout-v1.md POST /orders.
