---
issue_id: "SF-P4-CHKO-172"
name: "citation-ignore hides whole line, untested"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CHKO"
github_issue: "None"
---
# The `citation-ignore` marker blanks the entire line, and the checker has no test for either new rule.

## Summary

### Description

`check-citations.mjs:62` blanks every line containing `citation-ignore`. Architecture README lines are long paragraphs (one bullet per line), so one marker hides every real cite in that bullet. The marker is documented ("keep real cites off it"), and only the README bullet at `docs/architecture/README.md:200` uses it today. The script has no test file.

### Expected behavior

* A marker hides only the syntax example it is next to, or the script lists the lines it skipped.

### Actual behavior

* A line with a broken cite plus the marker exits 0 (scratch `t2.md`).

### Potential Impact

* A future editor can silence a real broken cite by accident. Low: needs the marker in the same bullet.

### Suggested Action Items

- [ ] `Tooling`: print the count of marked lines in the OK summary, and add a scratch test for the URL and marker rules.

### Screenshots

None: command line.

### References

- Report items: SF-P4-CHKO-172 (related: SF-P4-CHKO-171).
- Found in: audit of a97a588, 2026-12-24.

## Detail

**Issue classification:** Hardening of a documented trade-off.

**Root cause:** Line-level skip by design.

**Evidence:**

- Scratch `t2.md`: broken cite plus `citation-ignore` on one line: `OK: 0 citations checked`, exit 0.

**Not checked:** None.

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** `tools/docs/check-citations.mjs` prints how many lines `citation-ignore` skipped in the OK summary and its header says the marker hides the whole line; new `tools/docs/check-citations.test.mjs` (node:test, run `node --test "tools/docs/*.test.mjs"`) covers URL alone, cite after URL in `<a href>`, markdown link plus broken cite, marker line, real broken cite and the repo run (6 pass).

**Re-audit 2026-12-24 (1653656):** Closed. check-citations.mjs:62-65 counts marked lines and prints them in the OK line; check-citations.test.mjs has 6 tests, `node --test "tools/docs/*.test.mjs"` 6 pass, `node tools/docs/check-citations.mjs` OK 202 citations (1 line skipped). Each test fails on its regression (URL regex widened, count removed, marker skip removed). Not tested: running the tests against a mutated checker copy.
