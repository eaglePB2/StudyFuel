Title: [SF-P4-CHKO-154..157] Late-payment sweep: robustness and test follow-ups

Medium · CHKO

### Description

The sweep `payments:sweep-late` passed QA. These four follow-ups remain.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-154](SF-P4-CHKO-154.md) | Orders that never resolve are retried for 3 days and can fill the 100-order batch | Medium |
| [SF-P4-CHKO-155](SF-P4-CHKO-155.md) | Race and idempotency tests do not prove their claims | Medium |
| [SF-P4-CHKO-156](SF-P4-CHKO-156.md) | A failed refund prints "0 error(s)" and exits 0 | Low |
| [SF-P4-CHKO-157](SF-P4-CHKO-157.md) | The overlap lock lasts up to 24 hours after a crash | Low |

### Expected behavior

* A failing order never blocks newer ones.
* Tests fail when the lock, status re-check or idempotency key is removed.
* The command output and exit code show failed refunds.
* A killed run blocks the next sweep for minutes, not hours.

### Actual behavior

* See each finding file.

### Potential Impact

* Late payments may wait longer than intended; operators cannot see unrefunded students.

### Suggested Action Items

- [ ] `Backend`: 154 - rotate or cap retries; treat "already refunded" as refunded.
- [ ] `Backend`: 155 - assert idempotency header, make the race test real, add batch-limit and empty-secret tests.
- [ ] `Backend`: 156 - count refused refunds; non-zero exit when all fail.
- [ ] `Backend`: 157 - `withoutOverlapping(10)`.

### Screenshots

None: backend only.

### References

- Report items: SF-P4-CHKO-154 to 157 in docs/qa/QA-SF-P4-REFUNDSWEEP/
- Found in: audit 2026-12-24, review of commit 75a81e1
- Related: SF-P4-CHKO-131 (closed by this change)
- Fixed in: QA-SF-P4-SWEEPHARD (docs/qa/QA-SF-P4-SWEEPHARD/)
