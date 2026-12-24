---
phase: "P4"
module: "CHKO"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 4
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P4 Cart & Checkout — Late payment refund sweep

**Verdict: PASS.** No open bug or vulnerability. `payments:sweep-late` closes SF-P4-CHKO-131: it reuses the one `refundIfPaid` path (row lock, status re-check, idempotency key), so it refunds once even beside the webhook or a capture call.

Four Wishlist items remain. Orders that fail for good are retried every 5 minutes for 3 days and can fill the 100-order batch (SF-P4-CHKO-154). The race and idempotency tests do not prove their claims (155). A failed refund is reported as "0 error(s)" with exit code 0 (156). The overlap lock has a 24-hour default expiry (157).

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-154](SF-P4-CHKO-154.md) | Orders that never resolve are retried for 3 days and can fill the batch | Medium | None |
| [SF-P4-CHKO-155](SF-P4-CHKO-155.md) | Race and idempotency tests do not prove their claims | Medium | None |
| [SF-P4-CHKO-156](SF-P4-CHKO-156.md) | A failed refund prints "0 error(s)" and exits 0 | Low | None |
| [SF-P4-CHKO-157](SF-P4-CHKO-157.md) | withoutOverlapping lock outlives a crashed run by up to 24 hours | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P4-CHKO-158](SF-P4-CHKO-158.md) | SF-P4-CHKO-131 is closed: a late payment is refunded with no webhook |
| [SF-P4-CHKO-159](SF-P4-CHKO-159.md) | Eligibility query selects only dead, unrefunded Stripe orders in the window |
| [SF-P4-CHKO-160](SF-P4-CHKO-160.md) | Sweep, capture call and webhook share one lock-guarded refund path |
| [SF-P4-CHKO-161](SF-P4-CHKO-161.md) | One failing order does not stop the batch |
| [SF-P4-CHKO-162](SF-P4-CHKO-162.md) | Security review of the diff found nothing reportable |

## 4. Scope and method

- Reviewed `git diff main...HEAD` (commit 75a81e1 on 9a7ed49): `backend/app/Console/Commands/SweepLatePayments.php`, `backend/app/Services/OrderCapture.php`, `backend/routes/console.php`, `backend/tests/Feature/Orders/SweepLatePaymentsTest.php`, docs. About 230 changed lines, of which 59 are logic, so the `ponytail-review` second pass was not run.
- Read the connected code: `StripeGateway`, `Order` scopes (`expirable`, `uncaptured`), `ExpireOrders`, `OrderController::cancel` and the checkout replace step, `PaymentServiceProvider`.
- Tests run by QA (Docker project refundsweep): `SweepLatePaymentsTest` 10 passed (62 assertions). Task session's full run, not repeated: 1550 passed, 1 skipped, 0 failed; `check-citations` OK (202).
- Security review (skill `security-review`): no finding at confidence 8 or higher. See SF-P4-CHKO-162.
- Not a UI change: no axe run needed.
- Author decisions judged, not flagged: direct `StripeGateway` use, no new gateway method, PayPal and fake not swept, no admin audit entry for the automatic refund. All four are consistent with the existing webhook path.

## 5. Not checked

- No live Stripe sandbox run, no real concurrent run of two processes (the fake HTTP layer is single-threaded).
- Stripe's idempotency-key retention (documented as 24 hours) against the 3-day window: reasoned, not tested; a repeated refund of a fully refunded charge is refused by Stripe.
- That the scheduler process runs in the deployed environment (same dependency as `orders:expire`).

## 6. Re-audits

None.
