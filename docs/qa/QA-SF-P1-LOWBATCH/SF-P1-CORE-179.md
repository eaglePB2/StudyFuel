---
issue_id: "SF-P1-CORE-179"
name: "Citation script fails prose and URLs"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The new catch-all in tools/docs/check-citations.mjs:25 reports any text matching .php:: that no pattern claims, with no way to mark prose or a URL as not a citation.

## Summary

### Description

A doc may write the syntax itself (`.php::`) or a URL ending in `index.php::x` without failing the check.

### Expected behavior

* Text such as `.php::` in prose is exit 1 as "looks like a PHP citation".

### Actual behavior

* A scratch file with a bare `.php::` in prose and `https://example.com/a/index.php::foo` exits 1 with both reported (the URL as `//example.com/a/index.php::foo`). No file in the 43 checked files trips it today (repo run OK, 200 citations).

### Suggested Action Items

- [x] `Docs`: add a skip rule (the existing "no " prefix rule at line 63 is the model) or document in the header that such text must be reworded.

### Screenshots

None. Text only.

### References

- Report items: SF-P1-CORE-179
- Found in: audit 2026-12-24, branch claude/low-wishlist-batch-771197 (661b144)

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Loud-by-design catch-all with no escape hatch; a deliberate trade-off, so Low.

**Evidence:**

- Scratch run 2026-12-24 (see report section 4).

**Not checked:** None.

## History

**Re-audit 2026-12-24 (audit-domains-batch, commit a97a588):** Closed. `tools/docs/check-citations.mjs` now blanks any `scheme://` URL and any line containing the word `citation-ignore` before matching; both rules are in the script header and in docs/architecture/README.md (bullet "Prose that is not a citation"). Scratch files outside the repo: a URL `https://example.com/a/index.php::foo` exits 0; a prose line marked `citation-ignore` exits 0; a bare `Weird.php::nothing` exits 1 (also when a URL sits on the next line); the repo run is OK, 202 citations in 43 files (same count as the unchanged script). Not checked: URLs without a scheme, and the marker skips the whole line, so a real cite on a marked line is not checked.

**Follow-up 2026-12-24:** SF-P4-CHKO-171 found the URL skip too greedy (it blanked a cite written right after a URL). Fixed in this follow-up: the URL skip now stops at whitespace and the delimiters `" ' < > ) ] backtick`.
