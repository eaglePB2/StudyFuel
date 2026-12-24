---
issue_id: "SF-P4-CHKO-157"
name: "Overlap lock outlives crashed run"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# The withoutOverlapping lock outlives a crashed run by up to 24 hours.

## Summary

### Description

`Schedule::command(...)->withoutOverlapping()` (routes/console.php:12) uses Laravel's default lock expiry of 1440 minutes. If a run is killed (deploy, out of memory) the lock stays and no sweep runs until it expires.

### Expected behavior

* A killed run blocks the next sweep for at most a few minutes.

### Actual behavior

* Up to 24 hours without a sweep. The same holds for `orders:expire`.

### Potential Impact

* Late payments stay unrefunded for hours after a deploy that kills a run.

### Suggested Action Items

- [ ] `Backend`: Use `->withoutOverlapping(10)` for this command (and consider it for `orders:expire`).

### Screenshots

None: not visible in the UI.

## Detail

**Issue classification:** Operational robustness.

**Root cause:** Default mutex expiry.

**Evidence:**

- The scheduling test asserts only `withoutOverlapping === true`, not the expiry (SweepLatePaymentsTest.php:152-158). Laravel default recalled from framework behaviour, not run here.

**Not checked:** The exact expiry in the installed Laravel version.

## History

Closed 2026-12-24 by QA-SF-P4-SWEEPHARD. Laravel 13.48.0 defaults `withoutOverlapping()` to 1440 minutes (`vendor/laravel/framework/src/Illuminate/Console/Scheduling/ManagesAttributes.php:88,186`). `payments:sweep-late` now uses 10 minutes (two intervals) and `orders:expire` 5 (`backend/routes/console.php`). The lock is only an optimisation: correctness comes from the row lock and the idempotency key, so a run that outlives the lock cannot double refund. Tests assert both values.
