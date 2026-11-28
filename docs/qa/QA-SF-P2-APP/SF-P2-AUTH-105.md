---
issue_id: "SF-P2-AUTH-105"
name: api_client and session import cycle
type: Wishlist
status: Open
severity: Low
module: "AUTH"
---
### core/api/api_client.dart imports features/auth/session_notifier.dart, which imports api_client.dart for tokenStoreProvider.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Refactoring
> - **Observation:** Circular import between dioProvider and sessionProvider. It works because the 401 callback uses ref.read lazily, but core depends on a feature and the cycle breaks if anyone switches to ref.watch.
> - **Root Cause:** app/lib/core/api/api_client.dart:6,17-19; app/lib/features/auth/session_notifier.dart:4
> - **Impact:** Maintenance risk only; no runtime fault found (tests pass, no provider cycle error).
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Move tokenStoreProvider to its own file and expose an onUnauthorized hook provider that the session notifier registers, so core does not import the feature.
