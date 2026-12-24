---
phase: "P4"
module: "CHKO"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 3
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P4 Cart & Checkout — Refund sweep hardening

**Verdict: PASS.** No open bug or vulnerability. The change closes SF-P4-CHKO-154 to 157 and each closing note is true against the code.

The once-only refund guarantee is intact: `refunded` is recorded without a refund only for Stripe's `charge_already_refunded`. Three Wishlist items remain: exit 1 is reported as an exception on every run for a permanently refused order (SF-P4-CHKO-163), the admin refund ignores the new flag (164), and import order (165).

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-163](SF-P4-CHKO-163.md) | Exit 1 reported as an exception every run for a stuck refusal | Low | None |
| [SF-P4-CHKO-164](SF-P4-CHKO-164.md) | Admin refund ignores alreadyRefunded | Low | None |
| [SF-P4-CHKO-165](SF-P4-CHKO-165.md) | Imports out of alphabetical order | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P4-CHKO-166](SF-P4-CHKO-166.md) | Once-only refund guarantee intact; already-refunded recorded only for Stripe's code |
| [SF-P4-CHKO-167](SF-P4-CHKO-167.md) | Ordering and updated_at touch are safe |
| [SF-P4-CHKO-168](SF-P4-CHKO-168.md) | Other callers and audit log unchanged |
| [SF-P4-CHKO-169](SF-P4-CHKO-169.md) | Closures of 154-157 are true; tests and docs match |
| [SF-P4-CHKO-170](SF-P4-CHKO-170.md) | Security review of the diff: nothing reportable |

## 4. Scope and method

- Reviewed `git diff 8775983..f34daf4`: 10 code, test and doc files, about 175 changed lines, of which about 60 are logic, so the `ponytail-review` second pass was not run.
- Read the connected code: `Services/Admin/Refunds.php`, `FakeGateway`, `PayPalGateway`, the Payment unique index, vendor `ScheduleRunCommand` and `Event`.
- Tests: not run by QA (the full Pest suite was running in the shared test database). Cited from the session: `SweepLatePaymentsTest` 18 passed (201 assertions); mutation check: removing the batch rotation `orderBy` fails "lets a newer late payment through behind a full batch". `check-citations` OK (202).
- Security review: skill `security-review`, applied by hand; no finding at confidence 8 or higher (SF-P4-CHKO-170).
- Not a UI change: no axe run needed.

## 5. Not checked

- Full-suite result (the session appends it). Pint (no PHP outside Docker).
- Mutation of the idempotency header and the empty secret was reasoned, not run.
- No live Stripe sandbox, no real two-process run, no real monitor on `ScheduledTaskFailed`.

## 6. Re-audits

None.
