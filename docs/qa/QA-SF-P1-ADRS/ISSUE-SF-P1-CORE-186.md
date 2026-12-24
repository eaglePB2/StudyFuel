<!-- Closed 2026-12-24 at re-audit: fixed in the working tree, do not post. -->
Title: [SF-P1-CORE-186] 0003 cites the wrong file for the admin placeholder

Medium · CORE

### Description

0003-one-role-based-flutter-app.md:30 links admin_hidden.dart, which defines AdminHidden (a hide reason), not the admin page.

### Expected behavior

* The link supports the sentence.

### Actual behavior

* It points to an unrelated model; the page is app/lib/features/auth/admin_placeholder_screen.dart.

### Potential Impact

* Readers take an unsupported statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Replace the link at 0003:30.

### Screenshots

None: documentation change, no UI.

### References

- Report items: [SF-P1-CORE-186](SF-P1-CORE-186.md)
- Found in: QA-SF-P1-ADRS audit, 2026-12-24, by reading each record against its sources.
- Related: docs/decisions/README.md
