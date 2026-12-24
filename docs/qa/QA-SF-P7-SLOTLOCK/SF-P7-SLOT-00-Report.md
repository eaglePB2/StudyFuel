---
phase: "P7"
module: "SLOT"
date: "2026-12-24"
auditor: "Ian"
bugs: 0
wishlists: 1
passes: 2
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P7 Pickup slots — Slots (merchant lock fix, SF-P7-SLOT-001)

**Verdict: PASS.** Audit 2026-12-24 of the uncommitted diff on claude/sf-p7-slotlock-309be8 (base af69171). The merchant row lock at order create is now FOR NO KEY UPDATE, so it no longer blocks the FOR KEY SHARE of other order inserts while the gateway call runs. Lock order is unchanged and capture keeps FOR UPDATE with no network call inside its transaction. No open bugs. One Low wishlist: docs/api/pickup-slots-v1.md:36 still says FOR UPDATE. SF-P7-SLOT-001 is closed.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P7-SLOT-015](SF-P7-SLOT-015.md) | The API doc Locking section still names FOR UPDATE for the create path | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P7-SLOT-016](SF-P7-SLOT-016.md) | Create takes the merchant lock FOR NO KEY UPDATE and the test pins it |
| [SF-P7-SLOT-017](SF-P7-SLOT-017.md) | Lock order is unchanged and no merchant FOR UPDATE spans the gateway call |

## 4. Scope and method

- Reviewed: OrderController.php:71-73, PickupSlotsTest.php (renamed lock test), docs/decisions/0008 Concurrency bullet; read OrderCapture.php:40-100 and :174-179.
- Grep of backend/app: the only merchant lock besides create is OrderCapture.php:176 (FOR UPDATE).
- Tests: PickupSlotsTest re-run, 45 passed (140 assertions). Full suite supplied by the caller: 1 skipped, 1575 passed (7178 assertions).
- Second pass (ponytail-review) applied by hand: no further candidates beyond SF-P7-SLOT-015. Not a UI change, so no axe run.

## 5. Not checked

- No real two-connection Postgres test of the lock conflict matrix; it follows the documented Postgres behaviour (NO KEY UPDATE does not conflict with KEY SHARE, conflicts with itself and FOR UPDATE).
- The test was not run against the old code; judged by reading (see SF-P7-SLOT-016).

## 6. Re-audits

2026-12-24 (af69171 plus uncommitted diff): [SF-P7-SLOT-001](../QA-SF-P7-SLOT/SF-P7-SLOT-001.md) Closed.
