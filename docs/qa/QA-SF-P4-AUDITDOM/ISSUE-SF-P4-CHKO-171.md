Title: [SF-P4-CHKO-171] Citation checker URL rule hides an adjacent broken cite

Medium · CHKO

### Description

`tools/docs/check-citations.mjs:62` blanks a URL with `\S+`, which runs to the next space. A cite touching a URL, as in an HTML anchor, is blanked too and a broken one passes.

### Expected behavior

* A URL hides only itself.
* A broken cite next to a URL exits 1.

### Actual behavior

* `<a href="https://x.example/a">backend/app/Nope/Missing.php::gone</a>` gives `OK: 0 citations checked`, exit 0.

### Steps to Reproduce

1. Save the line above to a scratch file.
2. Run `node tools/docs/check-citations.mjs <file>`.

### Environment

- OS: Windows 11
- App Version: a97a588, local
- Browser: not applicable

### Potential Impact

* Broken cites in diagram footers could pass. None today (202 checked before and after).

### Suggested Action Items

- [ ] `Tooling`: end the URL match at a quote, angle bracket, parenthesis or space; add a scratch test.

### Screenshots

None: command line.

### References

- Report items: [SF-P4-CHKO-171](SF-P4-CHKO-171.md); SF-P1-CORE-179 depends on it.
- Found in: audit 2026-12-24, review of a97a588
- Related: SF-P4-CHKO-172
- Fixed in: aa0a610 (verified in re-audit 2026-12-24, status Closed). No GitHub issue needed; do not post this draft.
