---
issue_id: "SF-P1-CORE-186"
name: "Wrong file cited for admin placeholder"
type: "Bug"
status: "Closed"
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

**Re-audit 2026-12-24 (0e30f27 plus uncommitted working tree):** Closed. 0003:30 now links app/lib/features/auth/admin_placeholder_screen.dart and app_router.dart; both exist, and app_router.dart:95-96 builds AdminPlaceholderScreen for Routes.admin.

**Closed 2026-12-24:** Fixed by code-worker in docs/decisions, no pull request or commit yet; accepted by qa-reviewer re-audit. Checked by: read the diff against each source and ran `node tools/docs/check-citations.mjs` (OK, 202 citations in 43 files). Not tested: None
