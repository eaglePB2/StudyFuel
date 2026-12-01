---
issue_id: "SF-P4-CART-011"
name: Merchant precedence and closing_soon boundary
type: Verification
status: Closed
module: "CART"
---
### Merchant rules fire in contract order and the cutoff boundary is exact.
> [!check]  Detailed Verification
> - **Test Case:** QuoteTest.php:77-130 and tests/Unit/OpeningHoursCloseTest.php; OpeningHours::secondsUntilClose, CheckoutQuoter.php:72-84.
> - **Result:** merchant_unavailable beats merchant_closed; closes_at and break_starts_at are exclusive; exactly 30:00 left is orderable, 29:59 left is closing_soon, both before closing and before a break; after the break only closing matters; cutoff comes from config; campus timezone used. Sub-second tolerance (up to 1 s) is immaterial.
> - **Conclusion:** Meets the Order rules table.
