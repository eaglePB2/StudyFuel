---
issue_id: "SF-P4-CHKO-123"
name: One payment either order
type: Verification
status: Closed
module: "CHKO"
---
### Webhook plus capture produce exactly one payment, one stock decrement and one Stripe lookup.
> [!check]  Detailed Verification
> - **Test Case:** Dataset test 'gives one payment whichever of webhook and capture comes first' (both orders, webhook repeated): payments count 1, stock 3, order paid, one GET to Stripe; OrderCapture.php:67-80 returns early when the order is already paid.
> - **Result:** Step 3 re-locks the order and returns when paid, so concurrent calls cannot double-decrement stock. A truly parallel race was not run (single process).
> - **Conclusion:** Meets the brief.
