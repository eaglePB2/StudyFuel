---
issue_id: "SF-P4-CHKO-166"
name: "Once-only refund guarantee intact"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The once-only refund guarantee is not weakened, and `refunded` is recorded for no error except Stripe's `charge_already_refunded`.

**Test case:** Read OrderCapture.php:117-158 and StripeGateway.php:89-122. Tests `SweepLatePaymentsTest`: second call answers Refunded with one Stripe refund; stale id refunded or admin-refunded before the lock; `refund-{code}` header; "does not take a Stripe refusal for another reason as already refunded" (HTTP 500).

**Result:** Row lock (`lockForUpdate`), the status re-check and the idempotency key `refund-{code}` are unchanged. `alreadyRefunded` is set only when the wrapped exception is an `ApiErrorException` whose `getStripeCode()` equals `charge_already_refunded` (StripeGateway.php:102); network errors, 5xx, other 4xx and a missing secret all stay `Refused`. A refund Stripe really made earlier (key expired after 24 hours, crash before our save, or staff in the dashboard) is recorded as `refunded` with a null refund id, which is the true state. Session evidence: 18 passed (201 assertions), not rerun by QA.

**Conclusion:** Verified. Minor: a null `refund_id` on an automatic refund is new and documented (docs/payments/stripe.md:36).
