Title: [SF-P1-CORE-167..168] QA notes follow-ups after the compose cleanup

Low · CORE

### Description

Two wording follow-ups from the architecture refresh audit of 2026-12-23.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P1-CORE-167](SF-P1-CORE-167.md) | PAYSCHED report has no row or count for CHKO-153; CHKO-146 closed without a TPL-04 note | Low |
| [SF-P1-CORE-168](SF-P1-CORE-168.md) | CHKO-153 blames random hours; the seeder is already seeded, the clock is the suspect | Low |

### Expected behavior

* QA report counts match items; flaky-test notes name the right suspect.

### Actual behavior

* See table.

### Suggested Action Items

- [x] `Docs` (closed in 661b144): re-audit PAYSCHED: add 153 row, count 3, TPL-04 note in 146 (SF-P1-CORE-167).
- [x] `Docs` (closed in 661b144): reword 153 and its action item: suspect `$now`, not the seed (SF-P1-CORE-168).

### Screenshots

None; not visual.

### References

- Report items: SF-P1-CORE-167, SF-P1-CORE-168
- Found in: audit 2026-12-23, branch claude/arch-refresh-compose-cleanup-b70e39
