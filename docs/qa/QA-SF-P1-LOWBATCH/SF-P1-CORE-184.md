---
issue_id: "SF-P1-CORE-184"
name: "CHKO-153 stays Open, honestly"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The SF-P4-CHKO-153 write-up is supported by the files, says "Not proven" plainly, and the `DashboardDemoSeeder` precedent is right.

**Test case:** Read `PartnerSalesDemoSeederTest.php:12-16,56-62`, `Pest.php:293-300`, `PartnerSalesDemoSeeder.php:35-115`, `DashboardDemoSeeder.php:50-62`, `git show 07e6265`.

**Result:** `beforeEach` calls `salesNow()` (travelTo 2026-12-03 14:05 KL) and did so since the file was created (07e6265), so the clock theory in 168/153 is refuted for this test as written. The test diff only adds `first` and `last` `paid_at` to `demoFigures`. `DashboardDemoSeeder.php:57` is `new Randomizer(new Mt19937(20261210))` with the comment about global state; `PartnerSalesDemoSeeder.php:50` uses global `mt_srand`. The 405 versus 388 gap is larger than a clock effect on the last day alone could give (at most 16 draws per day, `mt_rand(6, 16)` at line 54). "Not proven" and the untried seeder change are stated. One sentence is overbroad (SF-P1-CORE-178). Full-suite and loop numbers are the task session's, not re-run.

**Observation, not a finding:** I found no mt_rand consumer between `mt_srand` (line 50) and the end of the loop. Draws inside the loop (`order()` lines 81-86, `rate()` 110) are the seeder's own and run only for orders not skipped by line 56. `Order`/`OrderItem` have no observers or listeners, `OrderCode` and `newPickupToken` use `random_int` and `random_bytes`, and the vendor Illuminate Database, Support, Events, Foundation and Cache code has only `Arr::shuffle` in `ConnectionFactory.php:206`, used for multi-host configs (`config/database.php` has a single host). The anomalous run was the first seed; first-seed cold paths and a reconnect inside the transaction are untested hypotheses, not findings. The local `Randomizer` fix would remove the whole class.

**Conclusion:** Pass; the item may stay Open as written.

**Re-audit 2026-12-24 (189c723):** SF-P4-CHKO-153 is now Closed by the seeder change (see SF-P1-CORE-185). The write-up statements verified above were true when the item was Open; its History keeps them.
