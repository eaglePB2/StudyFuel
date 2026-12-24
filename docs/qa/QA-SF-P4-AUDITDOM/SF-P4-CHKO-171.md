---
issue_id: "SF-P4-CHKO-171"
name: "Citation checker URL rule hides adjacent cites"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "CHKO"
github_issue: "None"
---
# The new URL skip in `check-citations.mjs` blanks everything up to the next space, so a broken cite written right after a URL passes.

## Summary

### Description

`tools/docs/check-citations.mjs:62` blanks `\b[a-z][\w+.-]*:\/\/\S+`. `\S+` runs to the next whitespace, not to the end of the URL. In HTML or SVG footers, where a link and its text touch (`<a href="https://x">backend/app/Missing.php::gone</a>`), the cite is blanked with the URL. The script header (line 343) promises "A real broken cite on any other line still fails".

### Expected behavior

* A URL hides only itself; a broken cite next to it is still reported.

### Actual behavior

* A scratch file with one broken cite after a URL in an anchor gives `OK: 0 citations checked`, exit 0. The same cite on its own line exits 1.

### Steps to Reproduce

1. Write a file containing `<a href="https://x.example/a">backend/app/Nope/Missing.php::gone</a>`.
2. Run `node tools/docs/check-citations.mjs <file>`.

### Potential Impact

* Docs check passes while a cite in `docs/architecture/src/*.html` or `*.svg` is broken. No current file is affected (202 citations before and after the change).

### Suggested Action Items

- [x] `Tooling`: end the URL match at `["'<>)\]\s]` (or require a trailing-punctuation set), and add a scratch test with the anchor case.

### Screenshots

None: command line.

### References

- Report items: SF-P4-CHKO-171. The closure of SF-P1-CORE-179 rests on this rule and should be re-checked after the fix.
- Found in: audit of a97a588, 2026-12-24, by running the script on scratch files.

## Detail

**Issue classification:** Bug (tooling): documented guarantee is false. Medium because it is a docs check, not product code, and nothing is hidden today.

**Root cause:** `\S+` is greedy over any non-space character, including `"`, `>`, `<` and the text that follows.

**Evidence:**

- Scratch `t1.html` (anchor with URL then broken cite): `OK: 0 citations checked in 1 files`, exit 0.
- Scratch `t3.md` (same cite alone): `1 citation problem(s) ... path does not exist`, exit 1.
- `node tools/docs/check-citations.mjs` on the repo: `OK: 202 citations`; the old script from 68383ab gives the same 202.

**Not checked:** Whether any footer in a future diagram uses an anchor next to a cite.

## History

**Fix 2026-12-24 (audit-domains-batch follow-up, uncommitted):** `tools/docs/check-citations.mjs` URL skip changed from `\S+` to `[^\s"'<>)\]`]+`, so a URL hides only itself; header comment states exactly that. Proof with fixtures outside the repo: `<a href="https://x">backend/app/Nope.php::gone</a>` exits 1 and names the cite; a URL alone (`https://example.com/a/index.php::foo`) exits 0; `[x](https://e.com/a.php::b) backend/app/Nope.php::gone` exits 1; a `citation-ignore` line exits 0; the repo run is `OK: 202 citations checked in 43 files`, exit 0. Status left for the re-audit.

**Re-audit 2026-12-24 (aa0a610):** Closed. `tools/docs/check-citations.mjs:63` now blanks `\b[a-z][\w+.-]*:\/\/[^\s"'<>)\]`]+`, so a URL hides only itself; the header comment (lines 7-8) says the same. Fixtures outside the repo (scratchpad `f/`), exit codes: anchor `<a href="https://x.example/a">backend/app/Nope/Missing.php::gone</a>` 1 (also single-quote variant and an SVG `<text>` pair); markdown link then broken cite 1; `(https://e.com/a) backend/app/Nope.php::gone` 1; URL then backtick then cite 1; `[1]` glued to the cite 1; URL with `?q=a::b` and nothing else 0, with a broken cite after a space 1; URL alone 0; `citation-ignore` line 0; repo run `OK: 202 citations checked in 43 files`, exit 0 (same as before the change). Not covered, judged acceptable: a cite glued to a URL with no delimiter (`https://e.com/a#backend/...`, `...;backend/...`, `...,backend/...`) or placed inside an unclosed `(` of a URL is still hidden, because those characters are legal in a URL and the text cannot be told apart from it. No pull request; no PO decision was needed. Not tested: no automated test was added (see SF-P4-CHKO-172).
