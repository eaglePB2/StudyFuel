---
issue_id: "SF-P5-ORDR-010"
name: P4 behaviour unchanged
type: Verification
status: Closed
module: "ORDR"
---
### Existing checkout behaviour and tests still hold.
> [!check]  Detailed Verification
> - **Test Case:** Full suite: 488 passed, 1902 assertions. The only edit to P4 tests is backend/tests/Feature/Checkout/CreateOrderTest.php:27-38, adding the new fields; capture, cancel, expiry, stock and throttle tests are untouched and green.
> - **Result:** Pass.
> - **Conclusion:** No P4 regression.
