---
issue_id: "SF-P2-AUTH-116"
name: "Unverified domains enabled by default"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "AUTH"
github_issue: "None"
---
# `.env.example` enables 21 Malaysian domains that the comment says were not verified, and each admits all of its subdomains.

## Summary

### Description

`backend/.env.example:64` is the file a new deploy copies. It lists 22 domains from the PO's notes, "NOT verified by us". A wrong or reassigned domain lets whoever owns its mailboxes register as a student (the email code still has to be read, so only inbox owners get in). The PO decided this on 2026-12-24 (ADR 0002); this item only records the risk.

### Expected behavior

* A production deploy states its own verified list.

### Actual behavior

* A copied `.env.example` enables all 22.

### Potential Impact

* Student accounts for people outside the intended universities; orders still need payment, so the exposure is low.

### Suggested Action Items

- [ ] `Decision`: keep as is, or ship only `student.example.edu` in `.env.example` and move the list to docs.

### Screenshots

None: configuration.

### References

- Report items: SF-P2-AUTH-116.
- Found in: audit of a97a588, 2026-12-24.
- Related: docs/decisions/0002-sanctum-email-password-auth.md.

## Detail

**Issue classification:** Configuration risk, accepted by the PO.

**Root cause:** Example file doubles as default.

**Evidence:**

- backend/.env.example:58-64. `phpunit.xml:33` pins the test list with `force="true"`, so tests do not depend on the file; `student.example.edu` stays first.

**Not checked:** Whether any compose or CI file copies `.env.example` for a shared environment (grep found none).

## History

**Closed 2026-12-24 (accepted):** Risk accepted by the PO (decision 2026-12-24, relayed by the manager): `.env.example` keeps the list; no change.

**Re-audit 2026-12-24 (1653656):** Closed (accepted). Record checked: decision of 2026-12-24 by the PO, relayed by the manager; `.env.example` unchanged in the diff. Not tested: None.
