---
issue_id: "SF-P4-CHKO-174"
name: "Migration rollback and deploy order"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# The nullable-admin migration cannot be rolled back once System rows exist, and code deployed before it makes automatic refunds roll back.

## Summary

### Description

`2026_12_24_100000_...php:19-21` `down()` sets `admin_id` NOT NULL, which fails on any System row. Separately, `auditAutomaticRefund` writes inside the refund transaction (`OrderCapture.php:159`), so if the code runs before `migrate`, the insert violates NOT NULL, the transaction rolls back and the refund is retried later (safe: idempotency key, `refund-{code}`), but the webhook answers an error until migrated.

### Expected behavior

* `down()` deletes or refuses with a clear message; the deploy notes say to migrate first.

### Actual behavior

* `down()` throws a database error; no deploy note.

### Potential Impact

* Rollback friction; a brief retry window at deploy. No money lost.

### Suggested Action Items

- [ ] `Backend`: make `down()` explicit (delete System rows or throw a readable exception); add "migrate before the new code serves traffic" to the deploy notes.

### Screenshots

None: backend only.

### References

- Report items: SF-P4-CHKO-174.
- Found in: audit of a97a588, 2026-12-24, by reading (guess: the Postgres error text was not run, the database was off limits).

## Detail

**Issue classification:** Operational edge case.

**Root cause:** Reversing a nullable change is data-dependent.

**Evidence:**

- Migration read. The FK constraint (`constrained('users')->restrictOnDelete()`, 2026_12_04_100100:13) is a separate constraint and stays; `AdminAuditLog` still throws on update and delete (AdminAuditLog.php:19-20), so immutability is unchanged.

**Not checked:** Migration run on PostgreSQL by QA (the lead's suite passed).

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** Migration `down()` throws a readable RuntimeException while System rows exist, otherwise restores NOT NULL; rows are never deleted. Deploy-order note added to `docs/payments/stripe.md` (sweep paragraph) and `backend/README.md` (Deploying a new version). No automated test: the suite runs on RefreshDatabase and `down()` would alter the schema mid-run; verified by reading.

**Re-audit 2026-12-24 (1653656):** Closed. Migration down() (…100000:19-23) throws a global-namespace RuntimeException (the file has no namespace, so it resolves) before any change when a System row exists; otherwise nullable(false)->change() restores NOT NULL (FK stays, no row touched). README.md:51-53 and stripe.md state migrate-first. Not run on PostgreSQL.
