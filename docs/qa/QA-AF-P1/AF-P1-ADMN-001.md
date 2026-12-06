---
issue_id: "AF-P1-ADMN-001"
name: Last-super-admin guard not locked
type: Bug
status: Closed
severity: Medium
module: "ADMN"
---
### The self and last-active-super-admin check in deactivate runs outside the DB transaction, so its row lock does nothing.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Concurrency / guard bypass
> - **Observation:** `Accounts::deactivate` calls `guardRemoval()` (backend/app/Services/Admin/Accounts.php:137) before `DB::transaction` starts (line 139). `guardRemoval` uses `lockForUpdate()` (line 206), which only holds inside a transaction; in autocommit the lock is released at once. The demote path (line 80) is correct because it is inside the transaction.
> - **Evidence:** Static: two super admins A and B each deactivate the other at the same moment; both checks see the other as an active spare, both writes succeed, zero active super admins remain. Not reproducible with the single-connection Pest suite (AccountRulesTest passes because it is sequential).
> - **Root Cause:** Guard and the write are not in one transaction (the status check at line 133 has the same gap).
> - **Impact:** With 2 super admins a double-click race or two sessions can leave the panel with no super admin who can manage admins; recovery needs `studyfuel:make-admin`. Low probability, but the spec requires the guard to be enforced server-side.
> - **Action Items:**
>   - [ ] `Backend`: Move the status check and `guardRemoval` inside the `DB::transaction` closure in `deactivate()`; add a test that the guard query runs in a transaction (e.g. DB::transactionLevel() > 0).
>   - [ ] `Frontend`: None


> [!check] 2026-12-04 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** `deactivate()` now runs the status check (Accounts.php:134-137) and `guardRemoval()` (line 138) inside `DB::transaction`, after `lock()` (line 133, `SELECT ... FOR UPDATE` plus re-read, defined at line 204). The guard's own `FOR UPDATE ... LIMIT 1` (line 218) now holds its lock until commit; on Postgres it locks the one spare super admin row and rechecks the predicate if that row changed concurrently. New test AccountRulesTest.php:82-95 asserts every FOR UPDATE runs at a transaction level above the test's base level; against c4537bb the guard's lock ran at the base level, so it fails there (reasoned from the old source, not run). Limit: the test checks lock placement, not a true two-connection race. Residual: mutual deactivation by two super admins deadlocks on Postgres and the loser gets an unhandled QueryException (see AF-P1-ADMN-012); the outcome is still safe (one of the two commits).
> - **Sign-off:** 
