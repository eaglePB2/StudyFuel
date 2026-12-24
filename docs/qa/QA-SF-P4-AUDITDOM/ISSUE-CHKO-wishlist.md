Title: [SF-P4-CHKO-172..175, SF-P2-AUTH-115..116] Audit-domains batch: follow-ups

Low · CHKO

### Description

The batch has one bug (own issue). These six Low items remain.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-172](SF-P4-CHKO-172.md) | `citation-ignore` hides the whole line; no checker test | Low |
| [SF-P4-CHKO-173](SF-P4-CHKO-173.md) | Audit log Admin filter cannot select System | Low |
| [SF-P4-CHKO-174](SF-P4-CHKO-174.md) | Migration `down()` fails with System rows; no deploy-order note | Low |
| [SF-P4-CHKO-175](SF-P4-CHKO-175.md) | Four docs still say every audit entry has an admin | Low |
| [SF-P2-AUTH-115](SF-P2-AUTH-115.md) | Domain matcher trusts config hygiene (empty or leading-dot entries) | Low |
| [SF-P2-AUTH-116](SF-P2-AUTH-116.md) | `.env.example` enables 21 unverified domains | Low |

### Expected behavior

* Each item as written in its file.

### Actual behavior

* See each finding file.

### Potential Impact

* Maintenance friction and operator error; no bypass or money risk found.

### Suggested Action Items

- [x] `Tooling`: 172 - list marked lines in the checker summary; add a test.
- [x] `Backend`: 173 - add a "System" filter option.
- [x] `Backend`: 174 - explicit `down()`; deploy note.
- [x] `Docs`: 175 - update the four places.
- [x] `Backend`: 115 - skip empty entries; strip `.`/`*.`.
- [x] `Decision`: 116 (accepted by the PO 2026-12-24, kept as is) - keep the list in `.env.example` or ship only the example domain.
- [x] `Tests`: SF-P2-AUTH-118 - pin the empty-entry guard (no-`@` input against `['']`).

### Screenshots

None: backend and docs.

### References

- Report items: docs/qa/QA-SF-P4-AUDITDOM/
- Found in: audit 2026-12-24, review of a97a588
- Fixed in: not yet
