---
issue_id: "SF-P1-CORE-125"
name: "Unsourced diploma claim, stale CLAUDE.md"
type: "Wishlist"
status: "Closed"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The README sentence about the 2023-24 diploma version has no source a reader can open, and `CLAUDE.md` still says payments are PayPal sandbox only.

## Summary

### Description

"The diploma version documented data-flow diagrams and an ERD but had no use-case diagrams" comes from the gitignored `docs/*.doc` reports, which a reader of the repo cannot open. The README also says all diagrams were "checked against the code", although this sentence cannot be. Separately, the README rightly notes that `CLAUDE.md` says PayPal sandbox while the code has three drivers.

### Expected behavior

* The sentence names its source file, or is dropped.
* `CLAUDE.md` stack decisions match the code (PO's call).

### Actual behavior

* No source named; `CLAUDE.md` unchanged.

### Potential Impact

* A reviewer cannot confirm the claim; a new session reading `CLAUDE.md` gets the payment design wrong.

### Suggested Action Items

- [ ] `Decision`: keep, source or drop the diploma comparison; update `CLAUDE.md` payment line? (PO decides.)

### Screenshots

None.

## Detail

**Issue classification:** Wishlist, Low.

**Root cause:** The statement is about a non-repo artefact.

**Evidence:**

- I searched the three `.doc` binaries by raw byte scan: they contain "data flow", "DFD", "ERD", "context diagram" and no "use case". That is weak support only (binary Word format, not parsed).

**Not checked:** The reports' real content.

## History

- 2026-12-23: Closed. Diploma sentence removed; CLAUDE.md now names Stripe (test mode) as the payment provider (PO order, SF-P1-DOCSWISH).
