Title: [SF-P1-CORE] Low wishlist batch follow-ups: stale drafts, 153 wording, citation catch-all

Low · CORE

### Description

Two open Low follow-ups (and one fixed) from the audit of the Low wishlist batch (661b144).

| Finding | What is wrong | Severity |
|---|---|---|
| [SF-P1-CORE-177](SF-P1-CORE-177.md) | Issue drafts and reports of closed items 165, 167, 168, 174 are not updated; History lines name no commit | Low |
| [SF-P1-CORE-178](SF-P1-CORE-178.md) | CHKO-153 says no Faker call exists outside the seeder; factories use fake() | Low |
| [SF-P1-CORE-179](SF-P1-CORE-179.md) | New `.php::` catch-all fails prose and URLs, no way to skip | Low |

### Expected behavior

* Drafts and reports match the item statuses, and closing notes name the commit.
* The 153 sentence claims only what was checked.
* The citation script either skips prose or documents that it cannot.

### Actual behavior

* See the table.

### Suggested Action Items

- [x] `Docs`: tick or fold the closed items in the three older drafts, add section 6 lines, add commit 661b144 to the History lines (SF-P1-CORE-177, closed 2026-12-24).
- [x] `Docs`: limit the Faker sentence in SF-P4-CHKO-153 to the seed loop (SF-P1-CORE-178, fixed in 189c723, re-checked).
- [x] `Tooling`: add a skip rule or a header note to `tools/docs/check-citations.mjs` (SF-P1-CORE-179, closed 2026-12-24).

### Screenshots

None; not visual.

### References

- Report items: SF-P1-CORE-177, SF-P1-CORE-178, SF-P1-CORE-179
- Found in: audit 2026-12-24, branch claude/low-wishlist-batch-771197
- Related: SF-P4-CHKO-153 stays Open (seeder change, not part of this batch)
