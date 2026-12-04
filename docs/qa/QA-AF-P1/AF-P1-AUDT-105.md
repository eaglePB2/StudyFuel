---
issue_id: "AF-P1-AUDT-105"
name: Audit log
type: Verification
status: Closed
module: "AUDT"
---
### Entries are written in the change's transaction, strip secrets, are immutable at model level, newest first, filterable.
> [!check]  Detailed Verification
> - **Test Case:** AuditLogTest: action sequence, only changed fields, secrets never stored, FK failure rolls the change back, filters by action/admin/date, subject link.
> - **Result:** All pass. Every service write path (create, update, invite, reset, deactivate, reactivate, super admin change, shop create/update/unlist, exports) records an entry.
> - **Conclusion:** Audit spec met; make-admin writes none by design (no actor).
