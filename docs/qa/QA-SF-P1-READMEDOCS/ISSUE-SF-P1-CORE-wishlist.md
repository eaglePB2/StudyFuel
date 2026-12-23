Title: [SF-P1-CORE] README and case study wishlist: counts, dates, captions, doc consistency

Low · CORE

### Description

Open follow-ups from the fact-check of the README rewrite, case study and docs edits (uncommitted, branch claude/wonderful-spence-d0b562).

### Expected behavior

* Counts carry a date or are dropped, and the integration row cites its dated report.
* The screenshot caption names the footage seed.
* The case study does not state a status that this change fixes.
* checkout-v1.md and stripe.md give the same restart advice.

### Actual behavior

* "47 report folders" is undated and "ends in a verdict" is loose.
* The integration date is said to be missing; it is in the ITSTACK report.
* The caption says "seeded demo accounts"; the data is the DemoFootageSeeder world.
* The case study calls SF-P1-CORE-084 "still open" while the ADR is fixed.
* `app` versus `app queue`.

### Suggested Action Items

- [ ] SF-P1-CORE-142: date or drop the QA folder count; reword "ends in".
- [ ] SF-P1-CORE-143: cite the ITSTACK report date at README.md:46.
- [ ] SF-P1-CORE-144: reword README.md:14, link docs/demo/footage.md.
- [ ] SF-P1-CORE-145: drop "still open"; consider naming Dockerfile instructions, not lines.
- [ ] SF-P1-CORE-146: align checkout-v1.md:122 with stripe.md:13.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-142](SF-P1-CORE-142.md), [SF-P1-CORE-143](SF-P1-CORE-143.md), [SF-P1-CORE-144](SF-P1-CORE-144.md), [SF-P1-CORE-145](SF-P1-CORE-145.md), [SF-P1-CORE-146](SF-P1-CORE-146.md)
- Found in: audit of 2026-12-23, by reading the docs against code and QA reports.
- Related: SF-P1-CORE-084
