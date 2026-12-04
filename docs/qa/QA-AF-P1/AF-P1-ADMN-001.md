---
issue_id: "AF-P1-ADMN-001"
name: Last-super-admin guard not locked
type: Bug
status: Open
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
