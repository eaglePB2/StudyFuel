---
issue_id: "SF-P1-CORE-076"
name: Base-guard test never reaches the data guard
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### The test named "refuses `base` ... on a database with real users" cannot fail if `wipeIsSafe()` is deleted, because the environment guard refuses first.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage gap (CORE-030 / CORE-031).
> - **Observation:** `DemoFootageTest.php:175-186`: the first two calls fail on the flag and on APP_ENV. The third sets `DEMO_FOOTAGE_ALLOW=1` but the app environment is `testing` (the test's own comment says so), so `DemoFootage.php:42` returns FAILURE on `! app()->environment('local')` before `wipeIsSafe()` (`DemoFootage.php:52, 74`) is ever called. The assertion "real user still exists" would also hold with no guard at all, and the allow branch (empty or footage-only database proceeds) is untested. `migrate:fresh` cannot run in the RefreshDatabase transaction, which is why it was skipped, but the guard method can be tested alone.
> - **Root Cause:** The new check sits behind two earlier guards that the test environment trips.
> - **Impact:** Medium: the one guard that stops a wipe of real data has no working test; a regression would pass CI. The code itself reads correct (checked: no table, or no non-`@footage.example` user).
> - **Action Items:**
>   - [ ] `Backend`: Make `wipeIsSafe()` testable (for example `app()->environment()` faked to `local` via `$this->app['env']`, with `Artisan::command` stubbed, or extract the check to a small class) and assert: refuses with a real user, allows empty and footage-only users, without calling `migrate:fresh`.
>   - [ ] `Frontend`: None

## History
**Re-audit 2026-12-22 (24301e6):** Closed. `DemoFootageTest.php:175-184` now runs `footageRun` (env swapped to local, `DemoFootageTest.php:24-38`) and asserts both refusal messages (`DemoFootage.php:41`, `:53`), so the data-guard line is reached and the test fails if `wipeIsSafe()` is removed. Commit 24301e6. Not tested: the allow branch (empty/footage-only database proceeds) and mutation of `wipeIsSafe()` (read, not executed).
