---
issue_id: "SF-P4-CHKO-161"
name: "Bad order does not stop batch"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# One failing order does not stop the batch.

**Test case:** "logs a Stripe outage on one order and carries on with the rest" and "survives a Stripe refund failure": one order's session lookup throws, the other is refunded.

**Result:** The `Throwable` catch (SweepLatePayments.php:49) logs a warning and continues; the broken order stays `created` and eligible. `StripeGateway::call` throws `PaymentGatewayException` when `STRIPE_SECRET` is empty, so that case is caught per order too (not covered by a test, see SF-P4-CHKO-155). The thrown message carries no key or Stripe body.

**Conclusion:** Works as stated.
