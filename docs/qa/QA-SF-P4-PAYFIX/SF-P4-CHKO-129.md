---
issue_id: "SF-P4-CHKO-129"
name: Log wording and race test depth
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### A webhook for an order an admin refunded logs 'refunded automatically', and the webhook/capture race is only tested in sequence.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Observability / test depth
> - **Observation:** StripeWebhookController.php:73 picks the info text from payment status Refunded alone, but an admin-refunded order (status refunded, payment refunded) also lands there via order_not_payable. StripeGatewayTest 'refunds once however webhook and capture race' runs hook and capture one after another; the row lock claim in OrderCapture.php:109 is not exercised concurrently.
> - **Root Cause:** Status-only match; no parallel test harness.
> - **Impact:** Slightly misleading log; the lock logic itself reads correct.
> - **Action Items:**
>   - [ ] `Backend`: Check the order status too (refunded means admin); note the concurrency limit in the test name or add a two-connection test.
>   - [ ] `Frontend`: None

> [!check] 2026-12-17 Re-Audit
> - **Status:** Still open (half fixed)
> - **Resolution:** Log wording fixed: StripeWebhookController.php:74-80 checks the order status Refunded first and logs an admin-refund message. The race test is still sequential, not parallel (StripeGatewayTest), so the item stays open at Low.
> - **Sign-off:**
