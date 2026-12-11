---
issue_id: "AF-P1-AUDT-003"
name: Audit log table has N+1 queries
type: Wishlist
status: Closed
severity: Medium
module: "AUDT"
---
### The audit log list loads each row's subject (and a merchant's owner) with a separate query.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Performance
> - **Observation:** `ListAdminAuditLogs` eager loads only `admin` (AdminAuditLogResource.php:42). `subjectLabel` and `subjectUrl` (lines 83-100) read `$log->subject`, a morphTo, per row, and `$subject->user` for shops. Static finding: about 25 to 50 extra queries per page of 25 rows.
> - **Root Cause:** morphTo not eager loaded.
> - **Impact:** Slow page as the log grows; only the page size bounds it.
> - **Action Items:**
>   - [ ] `Backend`: Add `->with(['admin', 'subject'])` and `morphWith([Merchant::class => ['user']])`; add a query-count assertion in AuditLogTest.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `backend/app/Filament/Resources/AuditLogs/AdminAuditLogResource.php:45-47` eager loads `admin` and `subject` with `morphWith([Merchant::class => ['user']])`. The query-count assertion from the action item was not checked.
> - **Sign-off:** 
