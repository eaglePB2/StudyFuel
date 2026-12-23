---
issue_id: "SF-P1-CORE-156"
name: "Citation script checks one file only"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# tools/docs/check-citations.mjs only reads docs/architecture/README.md unless given a path; the footers inside the 21 src HTML files and SVGs, and unprefixed cites such as `FaqPolicy::delete`, are not checked, and nothing runs it automatically.

## Summary

### Description

tools/docs/check-citations.mjs only reads docs/architecture/README.md unless given a path; the footers inside the 21 src HTML files and SVGs, and unprefixed cites such as `FaqPolicy::delete`, are not checked, and nothing runs it automatically.

### Expected behavior

* A documented command or CI step covers every file that carries citations.

### Actual behavior

* The architecture README (SF-P1-CORE-124's scope) is covered. The 06 footer rows in src/06-order-state.html and the SVG (twelve `::method` cites) are not. Non-PHP symbols (`::cartProvider`, `::payload`) match as any whole word, so a comment hit would pass.

### Suggested Action Items

- [ ] `Tooling`: accept several paths, or glob docs/architecture/src/*.html; `Decision`: add to CI or a pre-commit hook.

### Screenshots

None. Text only.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** Wording written before or without checking the neighbouring text.

**Evidence:**

- tools/docs/check-citations.mjs:9, :25-26. Tested with a scratch file: a missing method, a method of the wrong class's file and a class name used as symbol all failed correctly, so the PHP check itself is meaningful.

**Shortcut debt:** tools/docs/check-citations.mjs:16 `shortcut:` expands one level of `{a,b}` braces only; nested groups would fail as a missing path (visible, not silent).

**Not checked:** None

## History

- 2026-12-23: Closed (PO decision). The script now also checks the footers in docs/architecture/src/*.html and the SVGs; 190 citations in 43 files. Automation (CI) is still not set up.
