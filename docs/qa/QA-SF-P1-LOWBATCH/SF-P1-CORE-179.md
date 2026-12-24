---
issue_id: "SF-P1-CORE-179"
name: "Citation script fails prose and URLs"
type: "Wishlist"
status: "Open"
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

- [ ] `Docs`: add a skip rule (the existing "no " prefix rule at line 63 is the model) or document in the header that such text must be reworded.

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

None yet.
