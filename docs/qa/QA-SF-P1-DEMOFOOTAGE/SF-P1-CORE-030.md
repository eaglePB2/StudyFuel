---
issue_id: "SF-P1-CORE-030"
name: Wipe guard is env flags only
type: Wishlist
status: Open
severity: Medium
module: "CORE"
---
### The command wipes any database it is pointed at once APP_ENV is local and the flag is set.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Safety hardening
> - **Observation:** `DemoFootage.php:37` checks only `app()->environment('local')` and `env('DEMO_FOOTAGE_ALLOW')==='1'`; `base` then runs `migrate:fresh` (`DemoFootage.php:49`) on the configured connection. The normal dev stack is also APP_ENV=local, so a developer who exports the flag (or leaves it in `.env`) in the main stack loses the real dev database. The runner is safe because it sets the flag only per `exec` in project rec1 (`record.mjs:39`).
> - **Root Cause:** No check that the target database is the footage database.
> - **Impact:** A dev database with real test data is wiped by one command.
> - **Action Items:**
>   - [ ] `Backend`: Before `migrate:fresh`, refuse unless the DB is empty or already holds only `@footage.example` users (or DB_DATABASE matches a footage name).
>   - [ ] `Frontend`: None

> [!check] 2026-12-15 Re-Audit
> - **Status:** Still open
> - **Resolution:** Unchanged: the guard is still `APP_ENV=local` plus `DEMO_FOOTAGE_ALLOW=1` only (`DemoFootage.php:37`), with no database check before `migrate:fresh`. The new commits do not touch it.
> - **Sign-off:** 
