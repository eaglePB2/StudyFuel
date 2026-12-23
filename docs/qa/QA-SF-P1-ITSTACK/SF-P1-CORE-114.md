---
issue_id: "SF-P1-CORE-114"
name: "pumpUntilHittable taps different match"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# The rewritten `pumpUntilHittable` returns the last hit-testable match, not the last match, and no longer scrolls when a match is already hittable.

## Summary

### Description

`app/integration_test/support/helpers.dart:119-130`: the old code scrolled to `finder.last` and returned it. The new loop returns `finder.hitTestable().last` as soon as any match is hittable, and calls `ensureVisible(finder.last)` only while none is. With several matches (a list of similar buttons) it can tap an earlier row than before, or one clipped at the screen edge.

### Expected behavior

* The helper returns the same widget the old one did (the last match), or its doc comment states the new rule.

### Actual behavior

* It returns the last hit-testable match, possibly a different widget.

### Potential Impact

* A test could tap a different but still valid target and pass for the wrong row. No current test failed on this (22/22 PASS).

### Suggested Action Items

- [ ] `Tests`: add a doc comment stating "last hit-testable match", or keep `finder.last` as the target and only retry hittability.

## Detail

**Issue classification:** Wishlist, Low. Behaviour change inside a test helper; assertions elsewhere unchanged.

**Root cause:** The fix for list rebuilds (stale `finder.last` between frames) changed the target definition.

**Evidence:**

- Diff read: `git diff main...HEAD -- app/integration_test/support/helpers.dart`. Builder's `flutter analyze` clean and 22/22 PASS accepted, not rerun.

**Not checked:** Which call sites have more than one match.

## History

None yet.
