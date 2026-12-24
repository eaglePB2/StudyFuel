---
issue_id: "SF-P1-CORE-181"
name: "Schedule test reads correctly"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# `ExpireOrdersScheduleTest` asserts exactly one `orders:expire` event with expression `* * * * *` (closes SF-P4-CHKO-147).

**Test case:** Read `backend/tests/Feature/Orders/ExpireOrdersScheduleTest.php:6-11` against `backend/routes/console.php:11` (`Schedule::command('orders:expire')->everyMinute()->withoutOverlapping()`).

**Result:** The filter matches by `str_contains($e->command, 'orders:expire')`, then `toHaveCount(1)` and `expression` `'* * * * *'`, which is what `everyMinute()` sets. A deleted line gives 0 events and `everyFiveMinutes()` gives another expression, so both mutations the task session reported would fail. `withoutOverlapping()` is not pinned (fine: not claimed). I did not run the test or the mutations: no local PHP and the Docker stack was off limits.

**Conclusion:** Pass on reading; the run results are the task session's.
