---
issue_id: "SF-P1-CORE-185"
name: "Seeder own Randomizer, same draws"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# `PartnerSalesDemoSeeder` draws only from its own `Random\Randomizer(new Mt19937(20261203))`, in the same order and ranges as before (closes SF-P4-CHKO-153).

**Test case:** `git diff 661b144..HEAD` (189c723) for `backend/database/seeders/PartnerSalesDemoSeeder.php`; grep of the file for `mt_`, `rand(`, `shuffle`, `array_rand`; grep of the repo for the seeded figures.

**Result:** No `mt_srand`, `mt_rand`, `rand(`, `shuffle` or `array_rand` remains (only `$this->rng` at lines 55, 59, 60, 86, 88, 91, 115). Every old call maps one to one: `mt_rand(a, b)` to `getInt(a, b)`, same inclusive bounds (6-16, 0-count-1, 0-59 twice, 1-3 for want, 1-3 for quantity, 3-5, 0-3). In `setTime(...)` the hour index is still the first argument, then minutes, then seconds, so PHP evaluates them in the same order. `$this->rng` is set at line 55 inside the transaction before the loop, and `order()` and `rate()` are private and called only from `run()` after it (the quantity closure is non-static, so `$this` is bound). A transaction retry rebuilds the generator from the same seed. The stale `shuffle() would reseed` comment was dropped. Seeded figures pinned anywhere? No: the only hits for 388, 755400 and 789 outside `docs/qa` are SVG or HTML coordinates; the integration run and Dart test do not hard-code them. The test compares seed against seed, so it needs no change.

**Conclusion:** Pass. Reported by the task session, not re-run by QA: figures unchanged at the frozen clock (388 orders, 789 items, 755400 sen, first 2026-10-30 01:33:07 UTC, last 2026-12-03 04:13:27 UTC), 20 of 20 separate-process runs of the idempotency test, full suite 1540 passed, 1 skipped, 0 failed (6912 assertions; before 1539 / 1 / 1). Not checked by anyone: the rating stars and comments are not in the compared figures, so equality of those draws with the old stream rests on `getInt` and `mt_rand` using the same range algorithm, not on a test. Also, "0 failed" is one full-suite run: the flake was seen in one of two earlier full runs, so it shows no regression, not a proof of the fix.
