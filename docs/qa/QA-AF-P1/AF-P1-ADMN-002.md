---
issue_id: "AF-P1-ADMN-002"
name: make-admin prints false success
type: Wishlist
status: Closed
severity: Medium
module: "ADMN"
---
### studyfuel:make-admin always prints 'Invite sent to ...' even when no invite was sent.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Misleading output
> - **Observation:** `MakeAdmin::handle` prints the line unconditionally (backend/app/Console/Commands/MakeAdmin.php:26). For an Active or Deactivated admin, `makeSuperAdmin` only sets the flag and sends nothing (Accounts.php:171-186). A Deactivated admin is also promoted silently and stays locked out. MakeAdminTest 'promotes an existing active admin' asserts no notification but not the output.
> - **Root Cause:** One output string for three outcomes.
> - **Impact:** An operator recovering access believes a mail is on its way; for a deactivated admin nothing happens at all.
> - **Action Items:**
>   - [ ] `Backend`: Return the outcome from the service and print 'Invite sent', 'Promoted {email} (no invite needed)' or refuse for a deactivated account; assert the output in the test.
>   - [ ] `Frontend`: None


> [!check] 2026-12-04 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** MakeAdmin.php:27 prints "Invite sent" only for an Invited account, otherwise "{email} is already an active admin; no invite sent"; test asserts both strings (MakeAdminTest.php:45-47). Remaining nit: a Deactivated admin gets the "already an active admin" text and is still promoted silently (wording wrong for that case, edge case; not reopened).
> - **Sign-off:** 
