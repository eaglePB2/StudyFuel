---
issue_id: "SF-P4-CART-010"
name: Quote and cart rules match the contract
type: Verification
status: Closed
module: "CART"
---
### POST /checkout/quote returns the Quote shape, never writes, and encodes every line rule.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/QuoteTest.php (prices in request order; sold_out; insufficient_stock with stock; exactly the stock allowed; unavailable for inactive, another stall's and missing; 20x20 accepted; 14 validation cases; no writes); CheckoutQuoter.php and CartRequest.php read.
> - **Result:** assertExactJson on the full Quote (merchant, lines, total_sen, blocking, can_order, prep_minutes 30). total_sen counts only clean lines, unavailable lines have null name/price/stock and line_total_sen 0, unknown merchant is 404 not_found, malformed body 422, problems are data (200).
> - **Conclusion:** Meets docs/api/checkout-v1.md Resources and Order rules.
