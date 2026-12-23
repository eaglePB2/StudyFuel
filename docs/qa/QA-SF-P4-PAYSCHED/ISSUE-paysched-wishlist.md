Title: [SF-P4-CHKO-146..147] Scheduler follow-ups

Low · CHKO

### Description

Two small follow-ups after the orders:expire scheduler.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-146](SF-P4-CHKO-146.md) | Scheduler override blocks in compose.it.yml and compose.rec.yml are never started by the runners | Low |
| [SF-P4-CHKO-147](SF-P4-CHKO-147.md) | No test pins the orders:expire schedule entry | Low |

### Expected behavior

* Compose overrides match what the runners start.
* Removing the schedule entry fails a test.

### Actual behavior

* run.mjs and record.mjs start only app, queue, db and mailpit.
* ExpireOrdersCommandTest calls the command directly only.

### Potential Impact

* None at runtime; a deleted schedule line would silently fall back to lazy expiry.

### Suggested Action Items

- [ ] `Backend`: assert orders:expire is in Schedule::events() (SF-P4-CHKO-147).
- [ ] `Decision`: start scheduler in the IT and footage runners, or remove the overrides (SF-P4-CHKO-146).

### Screenshots

None; not visual.

### References

- Report items: SF-P4-CHKO-146, SF-P4-CHKO-147
- Found in: audit 2026-12-23, code review
