---
issue_id: "SF-P4-CHKO-126"
name: Failed refund never retried by Stripe
type: Bug
status: Closed
severity: High
module: "CHKO"
---
### When the automatic refund fails the webhook still answers 200, so Stripe never resends it and the student's money stays on Stripe.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Money safety / false retry guarantee
> - **Observation:** StripeWebhookController.php:57-60 calls logUnapplied (default branch, line 76 warns 'NOT refunded') and then always returns 200 `received`. OrderCapture.php:109-111 and docs/payments/stripe.md ('retried on Stripe's next webhook attempt') and docs/api/checkout-v1.md say the next webhook retry tries again; Stripe only retries on non-2xx. The only other retry is the student's own capture call, which the app does not make for a cancelled or expired order. The test StripeGatewayTest.php 'keeps the money visible and retries' re-sends the webhook by hand, which real Stripe would not do.
> - **Evidence:** Static read of the code path (tests not run by QA; run by the task session). Repro: pay a cancelled order's session, make POST /v1/refunds fail, post the signed webhook: response is 200, payment stays captured, nothing schedules another attempt.
> - **Root Cause:** Only the 'refund failed' outcome of OrderCapture is a JsonResponse with the original code (order_not_payable etc.), indistinguishable by status from 'nothing to refund'; logUnapplied only logs.
> - **Impact:** The one case the feature exists for (refund fails, e.g. Stripe outage) leaves the student charged for an order that never existed, with just a log line, exactly the gap CHKO-117 was meant to close.
> - **Action Items:**
>   - [ ] `Backend`: In the webhook, answer 503 in the 'charged and not refunded' branch (capture_id set, payment not refunded) so Stripe retries with backoff; adjust the retry test to assert 503; keep docs accurate.
>   - [ ] `Frontend`: None

> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** StripeWebhookController.php:57-59 now answers 503 'Refund pending' when logUnapplied returns false (charged, not refunded); logUnapplied at :68-85 returns false only for that case. StripeGatewayTest 'keeps the money visible and retries' asserts 503 and the NOT refunded warning, then 200 after the refund succeeds (run by the task session: full serial 1528 passed, 1 unrelated flake DashboardDemoSeederTest). stripe.md reworded to match; checkout-v1.md line 'webhook retry' is now true.
> - **Sign-off:**
