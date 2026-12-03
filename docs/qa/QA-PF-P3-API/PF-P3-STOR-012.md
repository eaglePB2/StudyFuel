---
issue_id: "PF-P3-STOR-012"
name: merchant_paused blocks create, capture unchanged
type: Verification
status: Closed
severity: -
module: "STOR"
---
### merchant_paused blocks quote and order create in the right order, and capture of an already-started payment still succeeds.
> [!check]  Detailed Verification
> - **Test Case:** CheckoutQuoter.php:70-88 (after merchant_closed, before closing_soon); MerchantPausedTest.php:45-92.
> - **Result:** Pass: quote returns blocking merchant_paused and can_order false, unblocks when the pause ends; POST /orders gives 422 cart_invalid with quote.blocking merchant_paused and creates no order; precedence unavailable > closed > paused > closing_soon proven; capture after pause returns 200 status paid (OrderController capture untouched in the diff).
> - **Conclusion:** Contract Checkout section implemented.
