Title: [SF-P1-CORE-083..085] Cold-start healthcheck follow-ups

Medium · CORE

### Description

Wishlist items left after the healthcheck and cold-start change (QA-SF-P1-COLDSTART).

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P1-CORE-083](SF-P1-CORE-083.md) | Fresh clone with empty vendor/: first `up -d` aborts as unhealthy (composer outlasts the 300 s start-period); a second `up -d` is needed | Medium |
| [SF-P1-CORE-084](SF-P1-CORE-084.md) | ADR 0001 line references stale; says opcache `validate_timestamps=0` | Low |
| [SF-P1-CORE-085](SF-P1-CORE-085.md) | 300 s start-period only about 56 s above the measured 244 s cold start | Low |

### Suggested Action Items

- [ ] `Decision`: accept a second `up -d` on first run, or install vendor in a one-off step? (083)
- [ ] `Docs`: README note on first run (083); fix ADR 0001 lines 23, 38 and the CMD reference (084)
- [ ] `Backend`: comment what to raise if the first request exceeds 300 s (085)

### References

- Report items: [P00-Report](QA-SF-P1-COLDSTART-P00-Report.md)
- Found in: audit 2026-12-22, uncommitted diff on top of 46a6f90
