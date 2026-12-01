---
issue_id: "SF-P4-CHKO-013"
name: Capture transaction semantics
type: Verification
status: Closed
module: "CHKO"
---
### Capture locks, re-checks stock first, is idempotent and handles decline, outage and expiry correctly.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Checkout/CaptureOrderTest.php (9 tests); OrderController.php:83-120 read.
> - **Result:** FOR UPDATE on the order and on foods in id order (no deadlock); a concurrent capture waits and then sees paid; second call 200 with captureCalls 1; decline keeps pending and a retry after approve succeeds; out_of_stock (stock 0 and 1) fails the order with the status kept, gateway calls 0, payment still created; exact stock allowed; expired at 10:15:01 refused and saved while 10:14:59 captures; cancelled/failed give order_not_payable; gateway exception gives 502, nothing changes, retry succeeds. The failure-after-capture window is SF-P4-CHKO-002.
> - **Conclusion:** Meets the capture section.
