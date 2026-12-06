---
issue_id: "AF-P1-ADMN-012"
name: Deadlock shows unhandled error
type: Wishlist
status: Open
severity: Low
module: "ADMN"
---
### Two super admins deactivating each other at once makes Postgres abort one transaction, and the panel does not catch that error.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Concurrency error handling
> - **Observation:** Each transaction locks its target row (Accounts.php:204), then the guard locks the other super admin (line 218), which the other transaction holds: lock cycle, Postgres raises deadlock_detected (40P01) in one. `AccountActions::guard` (AccountActions.php:26-35) only catches `AccountRuleException`, and `DB::transaction` has no retry attempts, so the loser surfaces as a `QueryException` (generic 500 or Livewire error modal).
> - **Root Cause:** No deadlock handling; no consistent lock order.
> - **Impact:** Data stays correct (one deactivation commits, the other is rolled back, so a super admin remains). The aborted admin sees a generic error instead of a message. Very low probability.
> - **Action Items:**
>   - [ ] `Backend`: Pass attempts (e.g. `DB::transaction($fn, 3)`) so Laravel retries a deadlock, which then fails with the proper "last super admin" rule message; or catch 40P01 in `guard()` and show a retry notification.
>   - [ ] `Frontend`: None
