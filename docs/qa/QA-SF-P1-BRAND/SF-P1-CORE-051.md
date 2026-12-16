---
issue_id: "SF-P1-CORE-051"
name: Whole session state watched in app.dart
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### `StudyfuelApp` rebuilds the whole MaterialApp on every session change, though it only needs the role.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Rebuild scope
> - **Observation:** `app/lib/app.dart:17` uses `ref.watch(sessionProvider).role`. The watch covers the whole state (user, status, token flags), so any session update (profile edit, refresh) rebuilds `MaterialApp.router`.
> - **Root Cause:** `.role` is read after `watch` instead of selecting it.
> - **Impact:** Small extra rebuilds; the navigator stays mounted, so no visible bug. Candidate from ponytail-review pass, confirmed by reading `session_notifier.dart`.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: `ref.watch(sessionProvider.select((s) => s.role)) == UserRole.merchant`.
