Title: [SF-P4-CHKO-146..147, 153] Scheduler follow-ups

Low · CHKO

### Description

Small follow-ups after the orders:expire scheduler.

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P4-CHKO-146](SF-P4-CHKO-146.md) | Scheduler override blocks in compose.it.yml and compose.rec.yml are never started by the runners | Low |
| [SF-P4-CHKO-147](SF-P4-CHKO-147.md) | No test pins the orders:expire schedule entry | Low |
| [SF-P4-CHKO-153](SF-P4-CHKO-153.md) | PartnerSalesDemoSeederTest "it is idempotent" failed once in the full suite (flaky, clock ruled out; root cause unproven) | Low |

### Expected behavior

* Compose overrides match what the runners start.
* Removing the schedule entry fails a test.

### Actual behavior

* run.mjs and record.mjs start only app, queue, db and mailpit.
* ExpireOrdersCommandTest calls the command directly only.

### Potential Impact

* None at runtime; a deleted schedule line would silently fall back to lazy expiry.

### Suggested Action Items

- [x] `Backend`: assert orders:expire is in Schedule::events() (SF-P4-CHKO-147, done 2026-12-24).
- [x] `Decision`: remove the overrides (SF-P4-CHKO-146, done).
- [ ] `Backend`: SF-P4-CHKO-153: the clock is ruled out (the test is already frozen); the stream diverges in the full suite only. Open: give the seeder its own `Randomizer(new Mt19937(...))` like DashboardDemoSeeder (seeder change, not done yet).

### Screenshots

None; not visual.

### References

- Report items: SF-P4-CHKO-146 (closed 2026-12-23), SF-P4-CHKO-147, SF-P4-CHKO-153
- Found in: audit 2026-12-23, code review
