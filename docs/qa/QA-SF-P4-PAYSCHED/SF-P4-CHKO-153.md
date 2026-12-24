---
issue_id: "SF-P4-CHKO-153"
name: "Flaky PartnerSalesDemoSeederTest idempotency test"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# PartnerSalesDemoSeederTest "it is idempotent" failed once in the full Pest suite and passes alone, so it is flaky.

## Summary

### Description

On 2026-12-23 `PartnerSalesDemoSeederTest` "it is idempotent" failed once in the full Pest suite. It passed when run alone and in a filtered 9-test run (see [SF-P4-CHKO-152](SF-P4-CHKO-152.md)). The seeder picks order hours with `mt_rand` (`PartnerSalesDemoSeeder.php:55`), seeded by `mt_srand(20261203)` at line 50, and the test compares counts and revenue after seeding twice.

### Expected behavior

* The test passes on every run, in any order and at any time of day.

### Actual behavior

* One failure in one full-suite run; not reproduced since.

## Detail

**Issue classification:** Wishlist, Low (flaky test, no production code involved).

**Root cause:** Not proven, but the clock is ruled out (corrected 2026-12-24, SF-P1-CORE-168, QA-SF-P1-LOWBATCH). The seeder does depend on the clock: `$now` (line 51) decides which orders are skipped (line 56). But the test already freezes it: `beforeEach` calls `salesNow()` (`PartnerSalesDemoSeederTest.php:13`, `Pest.php:296`, Thursday 2026-12-03 14:05 KL, in place since the file was created) and the seeder reads that frozen time. The failure was reproduced in one full-suite run on 2026-12-24 with first and last `paid_at` added to the comparison; the first seed gave 405 orders, 795 items, revenue 759550, last paid 2026-12-03 06:00:24 UTC; the second gave 388, 789, 755400, last 04:13:27 UTC, which is the figure every frozen-clock run gives. The first run matches no clock: sweeping the frozen time over 10:00, 12:30, 13:00, 14:05, 16:00 and 23:59 on that day gives only 385 to 393 orders. Its first `paid_at` (2026-10-30 01:33:07 UTC) equals the second run's, so the random stream began identically and diverged later, as if one stray draw hit the global `mt_rand` state mid-seed. What drew it is unidentified; no `rand` or `shuffle` call exists in `app/` or `database/` outside the seeder, and the seeder uses no factory (five factories call `fake()`, which uses the global `mt_rand`; correction 2026-12-24, SF-P1-CORE-178).

**Evidence:**

- Failed once in the full suite on 2026-12-23 (assertion text not kept) and once on 2026-12-24 (full diff above); the single test passed 26 of 26 runs in separate processes (6 on the unchanged test, 20 on the changed one) and in a 9-test filter. So it depends on state in the long full-suite process, not on the clock and not on the file alone.
- Clock sweep (scratch test, not kept): `[orders, revenue]` 385/745400 at 10:00, 388/755400 at 12:30, 13:00 and 14:05, 390/757900 at 16:00, 393/766100 at 23:59.
- `DashboardDemoSeeder.php:57` already avoids the global state with `new Randomizer(new Mt19937(20261210))`; `PartnerSalesDemoSeeder.php:50` uses the global `mt_srand`.

**Not checked:** Which call disturbed the stream; it was not identified. The fix removes the whole class of cause instead (see History).

## History

- 2026-12-23: Logged by QA-SF-P1-ARCHREFRESH.
- 2026-12-24: Re-examined (QA-SF-P1-LOWBATCH). The clock theory is refuted (see Root cause). The test now compares the first and last `paid_at` as well (`demoFigures`), which is what made the full-suite failure readable.
- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). Decision: the PO allowed a seeder change (relayed by the manager session). `PartnerSalesDemoSeeder` now draws from its own `Random\Randomizer(new Mt19937(20261203))`, like `DashboardDemoSeeder.php:57`; `mt_srand` and every `mt_rand` are gone, so nothing else in the process can shift its sequence. The seeded figures are unchanged (388 orders, 789 items, revenue 755400 sen, first paid 2026-10-30 01:33:07 UTC, last 2026-12-03 04:13:27 UTC, at the frozen test clock). Checked by: the single test 20 times in separate processes and one full Pest suite run; results in the QA-SF-P1-LOWBATCH report. Not tested: whether the stray draw came from the global generator (never identified); the fix makes that irrelevant, but a repeat failure would show it was something else.
