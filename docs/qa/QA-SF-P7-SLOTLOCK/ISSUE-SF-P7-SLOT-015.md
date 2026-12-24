CLOSED: fixed in 2063c26 and verified by QA-SF-P7-SLOTDOCTZ. Do not post.

Title: [SF-P7-SLOT-015] API doc still says FOR UPDATE

Low · SLOT

### Description

docs/api/pickup-slots-v1.md:36 says the merchant row lock is `FOR UPDATE`. Since SF-P7-SLOT-001 the create path uses `FOR NO KEY UPDATE`; capture keeps `FOR UPDATE`.

### Expected behavior

* The Locking section states the lock mode per endpoint, matching ADR 0008.

### Actual behavior

* One mode (`FOR UPDATE`) is given for both endpoints.

### Suggested Action Items

- [ ] `Backend`: Edit docs/api/pickup-slots-v1.md:36-38.

### Screenshots

None, documentation only.

### References

- Report items: [SF-P7-SLOT-015](SF-P7-SLOT-015.md)
- Found in: audit 2026-12-24, review of the SF-P7-SLOT-001 fix
- Related: docs/decisions/0008-fifteen-minute-pickup-slots.md
