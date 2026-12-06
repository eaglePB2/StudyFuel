---
issue_id: "AF-P1-ADMN-108"
name: lock() re-read keeps callers intact
type: Verification
status: Closed
module: "ADMN"
---
### The new `lock()` re-read does not drop unsaved state callers rely on.
> [!check]  Detailed Verification
> - **Test Case:** Code read of every caller of `Accounts::update/deactivate/reactivate/resendInvite`: EditAdmin.php:17, EditPartner.php:28 pass the form data as an array and `$record->refresh()` afterwards; AccountActions.php:48-69 pass clean table records. `lock()` uses `setRawAttributes(..., sync: true)` so the model is clean after re-read; no caller edits attributes before calling. Partner shop update still reads `$user->merchant` (relation not reset, fresh enough as it is loaded inside the same request). Tests: AuditLogTest update/shop cases, Partner and Admin resource tests.
> - **Result:** Pass. No dirty-attribute loss found.
> - **Conclusion:** No regression from the lock. Future callers must pass changes as data, not as a dirty model (not documented in the method docblock).
