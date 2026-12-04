---
issue_id: "AF-P1-AUDT-007"
name: Audit log immutable only in the model
type: Wishlist
status: Open
severity: Low
module: "AUDT"
---
### Immutability is enforced by Eloquent events only, not at the database.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Hardening
> - **Observation:** `AdminAuditLog` throws on updating/deleting (AdminAuditLog.php:16-17), but `AdminAuditLog::query()->update()`, `DB::table()` and `truncate` skip model events; the migration has no trigger or revoke.
> - **Root Cause:** Application-level guard only.
> - **Impact:** A future query or tinker session could change rows silently.
> - **Action Items:**
>   - [ ] `Backend`: Add a Postgres trigger that rejects UPDATE and DELETE, or document it as accepted.
>   - [ ] `Frontend`: None
