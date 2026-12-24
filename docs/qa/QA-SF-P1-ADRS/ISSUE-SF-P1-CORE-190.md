<!-- Closed 2026-12-24 at re-audit: fixed in the working tree, do not post. -->
Title: [SF-P1-CORE-190] Unsourced alternatives in 0004 and 0005

Medium · CORE

### Description

0005:27 (tests against a real provider) and 0004:26 (admin screens in the Flutter app) list alternatives no source says were considered.

### Expected behavior

* Each rejected alternative is sourced or marked "Inference:".

### Actual behavior

* Neither is marked.

### Potential Impact

* Readers take an unsupported statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Mark both "Inference:" or remove them.

### Screenshots

None: documentation change, no UI.

### References

- Report items: [SF-P1-CORE-190](SF-P1-CORE-190.md)
- Found in: QA-SF-P1-ADRS audit, 2026-12-24, by reading each record against its sources.
- Related: docs/decisions/README.md
