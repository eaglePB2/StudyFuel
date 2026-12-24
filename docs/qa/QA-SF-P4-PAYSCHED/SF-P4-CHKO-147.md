---
issue_id: "SF-P4-CHKO-147"
name: "Schedule registration is untested"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# No test pins that orders:expire is registered in the schedule, so deleting the line in routes/console.php leaves every test green.

## Summary

### Description

`backend/routes/console.php:11` registers `orders:expire` every minute, but no test asserts it. `ExpireOrdersCommandTest` calls the command directly. Also the scheduler container logs a database error every minute until `migrate` has created the `cache` and `cache_locks` tables (seen in `docker compose -p paysched logs scheduler` on an unmigrated database); `queue` behaves the same way.

### Expected behavior

* A test fails if the schedule entry is removed or its frequency changes.

### Actual behavior

* Removing the `Schedule::command` line breaks no test.

## Detail

**Issue classification:** Wishlist, Low (missing test).

**Root cause:** Only the command body is tested.

**Evidence:**

- `php artisan schedule:list` (with `CACHE_STORE=array`) shows `* * * * *  php artisan orders:expire`, so the entry exists today; nothing guards it.
- `ExpireOrdersCommandTest.php` has one test and never touches `Schedule`.

**Not checked:** A live scheduler tick on a migrated database (the stack database was not migrated and was not changed by QA).

## History

- 2026-12-24: Closed (QA-SF-P1-LOWBATCH). Added `backend/tests/Feature/Orders/ExpireOrdersScheduleTest.php`: exactly one scheduled event for `orders:expire`, expression `* * * * *`. Proved by mutation: with the `Schedule::command` line deleted the test fails (1 failed, 1 assertion); with `everyMinute()` changed to `everyFiveMinutes()` it fails (2 assertions); restored, it passes. The scheduler-container cache-table log noise on an unmigrated database stays a note, not a defect.
