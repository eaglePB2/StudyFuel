---
issue_id: "SF-P6-FAQ-111"
name: FAQ copy is fresh and true
type: Verification
status: Closed
module: "FAQ"
---
### Every FAQ answer is fresh, plain and matches what the app and API do.
> [!check]  Detailed Verification
> - **Test Case:** Compared every FAQ answer with orders-v1.md and checkout-v1.md.
> - **Result:** Seven topics as the contract lists. Cancel: students can only back out before approving payment (checkout-v1.md:104-105; stall cancellation is out of scope, orders-v1.md:118), matching the text. Ratings: per food line, 1-5, optional comment, editable, listed in reviews only with a comment (orders-v1.md:7, :95), matching. QR plus typed code fallback matches orders-v1.md:75. Only example names; no legacy text; the named screens and Forgot password path exist.
> - **Conclusion:** No false claims found.
