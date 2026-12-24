---
issue_id: "SF-P1-CORE-186"
name: "Wrong file cited for admin placeholder"
type: "Bug"
status: "Open"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# 0003 cites admin_hidden.dart as the admin placeholder page, but that file is an unrelated model.

## Summary

### Description

docs/decisions/0003-one-role-based-flutter-app.md:30 says the app carries a placeholder for the admin role and links app/lib/features/shared/admin_hidden.dart. That file defines `AdminHidden`, the parsed reason when an admin hides a food, stall or review. The link resolves, so the citation check passes, but it does not support the claim.

### Expected behavior

* Every claim in the record is backed by its cited source, or is marked "Inference:".

### Actual behavior

* The link at 0003:30 points to the wrong file. The route app_router.dart:95 builds `AdminPlaceholderScreen` from app/lib/features/auth/admin_placeholder_screen.dart.

### Potential Impact

* Readers take an unsupported or wrong statement as a recorded decision.

### Suggested Action Items

- [ ] `Docs`: Replace the link at 0003:30 with app/lib/features/auth/admin_placeholder_screen.dart (and optionally app_router.dart:95).

## Detail

**Issue classification:** Factual accuracy (decision record).

**Root cause:** The link at 0003:30 points to the wrong file. The route app_router.dart:95 builds `AdminPlaceholderScreen` from app/lib/features/auth/admin_placeholder_screen.dart.

**Evidence:**

- `grep -rn "class AdminPlaceholderScreen" app/lib` finds admin_placeholder_screen.dart; app/lib/features/shared/admin_hidden.dart:1-12 defines `AdminHidden` only.

**Not checked:** None

## History
