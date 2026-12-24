<!-- Closed 2026-12-24 at re-audit: fixed in the working tree, do not post. -->
Title: [SF-P1-CORE-188] 0007 misstates QA action items as options

Medium · CORE

### Description

0007-late-payment-refund-sweep.md:26 presents two parts of one action item in SF-P4-CHKO-131 as either-or, with shortened quotes.

### Expected behavior

* The record matches the item's wording.

### Actual behavior

* The item has one action item joining both with a semicolon.

### Potential Impact

* Readers take an unsupported statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Reword 0007:26 or mark it "Inference:".

### Screenshots

None: documentation change, no UI.

### References

- Report items: [SF-P1-CORE-188](SF-P1-CORE-188.md)
- Found in: QA-SF-P1-ADRS audit, 2026-12-24, by reading each record against its sources.
- Related: docs/decisions/README.md
