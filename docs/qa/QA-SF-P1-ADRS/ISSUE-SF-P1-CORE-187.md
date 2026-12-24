<!-- Closed 2026-12-24 at re-audit: fixed in the working tree, do not post. -->
Title: [SF-P1-CORE-187] 0007 details sweep hardening

Medium · CORE

### Description

0007-late-payment-refund-sweep.md:34 names the four open QA wishlist topics; only a one-line mention that hardening is in progress is wanted.

### Expected behavior

* One line: hardening in progress (already at line 3).

### Actual behavior

* Line 34 lists batch fill, test strength, exit codes and lock expiry.

### Potential Impact

* Readers take an unsupported statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Trim line 34 to the verdict and a report link.

### Screenshots

None: documentation change, no UI.

### References

- Report items: [SF-P1-CORE-187](SF-P1-CORE-187.md)
- Found in: QA-SF-P1-ADRS audit, 2026-12-24, by reading each record against its sources.
- Related: docs/decisions/README.md
