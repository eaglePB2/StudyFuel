---
issue_id: "SF-P7-SLOT-016"
name: "Create locks merchant FOR NO KEY UPDATE"
type: "Verification"
status: "Closed"
module: "SLOT"
github_issue: "None"
---
# Create takes the merchant lock FOR NO KEY UPDATE and the test pins it.

**Test case:** OrderController.php:73 uses lockForNoKeyUpdate() (Laravel Query\Builder.php:3470). The test 'locks the merchant row FOR NO KEY UPDATE while checking, never FOR UPDATE' (PickupSlotsTest.php:166-180) records every merchants query with a lock clause, requires at least one, and requires each to contain `for no key update` and not `for update`.

**Result:** PickupSlotsTest 45 passed (140 assertions), run 2026-12-24. On the old code the SQL ends in `for update`, so `toContain('for no key update')` fails; the test would fail. The substring `for update` does not occur inside `for no key update`, so the negative check is sound. Judged by reading, not run on the old code.

**Conclusion:** Correct. Slotted checkouts of one stall still queue behind each other, but no longer block the FOR KEY SHARE of other order inserts.
