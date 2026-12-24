---
phase: "P4"
module: "CHKO"
date: "2026-12-23"
auditor: "Ian"
bugs: 0
wishlists: 3
passes: 5
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P4 Cart & Checkout — Payment constraints and order expiry

**Verdict: PASS.** No open bugs. The unique payments.order_id index, the removal of PaymentStatus::Failed and the orders:expire sweep are correct: both migrations refuse loudly on bad data and reverse, the expiry rule lives in one scope, and paid or charged orders are never expired. Three Low wishlist items: unused scheduler overrides in the integration and footage stacks, no test that the schedule entry exists, and a flaky seeder idempotency test (found by the ARCHREFRESH review the same day).

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P4-CHKO-146](SF-P4-CHKO-146.md) | Scheduler overrides in compose.it.yml and compose.rec.yml are never used | Low | ISSUE-paysched-wishlist.md |
| [SF-P4-CHKO-147](SF-P4-CHKO-147.md) | No test pins the orders:expire schedule entry | Low | ISSUE-paysched-wishlist.md |
| [SF-P4-CHKO-153](SF-P4-CHKO-153.md) | Flaky PartnerSalesDemoSeederTest idempotency test | Low | ISSUE-paysched-wishlist.md |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P4-CHKO-148](SF-P4-CHKO-148.md) | Unique payments.order_id migration is safe and reversible |
| [SF-P4-CHKO-149](SF-P4-CHKO-149.md) | PaymentStatus::Failed removed, order failed kept, no leftovers |
| [SF-P4-CHKO-150](SF-P4-CHKO-150.md) | One expiry scope; paid and charged orders never expired |
| [SF-P4-CHKO-151](SF-P4-CHKO-151.md) | Scheduler service mirrors queue; compose files valid |
| [SF-P4-CHKO-152](SF-P4-CHKO-152.md) | Seeder idempotency flake is independent of this diff |

## 4. Scope and method

Uncommitted diff on claude/pay-unique-expiry-scheduler-b55b6f (base 1074567), 13 files. Pest in stack `paysched`: OrderSchemaTest, PaymentMigrationsTest, ExpireOrdersCommandTest 18 passed (44 assertions); a filtered `idempotent` run of 9 tests passed, including PartnerSalesDemoSeederTest. Full suite not re-run (builder: 1538 passed, 1 skipped, 1 flaky). `docker compose config -q` passed for the base, integration and recording files. No UI change, so no axe run.

## 5. Not checked

Live scheduler tick on a migrated database (the stack database was unmigrated; QA did not change it). Behaviour of a capture in flight during a sweep (existing lazy-path race). docs/architecture (out of scope).

## 6. Re-audits

**2026-12-24 (QA-SF-P1-LOWBATCH, SF-P1-CORE-167):** the report lacked the row for SF-P4-CHKO-153 and still counted two wishlist items; it now lists three. SF-P4-CHKO-146 was closed on 2026-12-23 (commit 7035c0b, closing note added in TPL-04 form). SF-P4-CHKO-147 is closed by the Low wishlist batch; SF-P4-CHKO-153 is closed with a corrected root cause: not the clock, fixed by giving the seeder its own random generator (see its History).
