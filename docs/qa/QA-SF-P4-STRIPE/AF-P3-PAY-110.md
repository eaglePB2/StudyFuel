---
issue_id: "AF-P3-PAY-110"
name: Stale PayPal wording left after neutral change
type: Wishlist
status: Open
severity: Low
module: "PAY"
---
### Some code comments, e2e names and docs still say PayPal where the refund wording became provider-neutral.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Consistency
> - **Observation:** e2e/admin/af-p3-orders.spec.ts:14,270,359 (header, step 'The PayPal error is shown', test title 'without a PayPal capture'); backend/app/Console/Dev/DemoRefundedOrder.php:20,28 ('refund it in PayPal' notice, 'no PayPal capture id'); docs/admin/af-p3-orders.md:5 'refunds through the PayPal gateway'. Assertions themselves match the new strings in OrderResource.php:163, Refunds.php:49, OrderRefunded.php:37, the four Pest files and docs/admin/af-p3-orders.md:49,87.
> - **Root Cause:** Wording changed in the strings, not in the labels around them.
> - **Impact:** Confusing for the next reader; no behaviour effect.
> - **Action Items:**
>   - [ ] `Backend`: Reword the DemoRefundedOrder text; update docs line 5.
>   - [ ] `Frontend`: None (e2e spec labels: reword the three PayPal labels)
