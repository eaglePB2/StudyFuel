---
issue_id: "SF-P6-PROF-113"
name: Session update flattened route stack
type: Bug
status: Closed
severity: High
module: "PROF"
---
### Every session state change refreshed go_router, so saving the profile or a new avatar rebuilt the stack and left Edit profile as the only route, with Save never leaving.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Navigation / router refresh scope
> - **Observation:** app_router.dart (before the fix) used `ref.listen(sessionProvider, (_, _) => refresh.value++)`. SessionNotifier.updateUser (profile save, avatar upload or remove) emits a new SessionSignedIn, which re-ran the redirect and rebuilt the pushed stack from the current location. After Edit profile > Save, the Edit screen stayed as the only route and the user could not get back.
> - **Evidence:** Found by app/integration_test/profile_flow_test.dart on emulator-5554 after the P6 API merged. Widget tests missed it because they use a fake router. Reproducing test: app/test/core/router/session_refresh_test.dart "saving the name pops Edit profile back to Profile" (real router). With the fix reverted it fails (expectation at session_refresh_test.dart:115, +5 -1); with the fix restored it passes.
> - **Root Cause:** The refresh listenable fired on every session change, not only on changes that can alter redirectFor.
> - **Impact:** The edit-profile and avatar flows were unusable on a real device (user stuck on Edit profile after saving).
> - **Action Items:**
>   - [x] `Backend`: None
>   - [x] `Frontend`: Refresh only when the redirect inputs change (done, see re-audit).

> [!check] 2026-12-02 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** app_router.dart:46-49 now refreshes only when `prev == null || redirectInputsChanged(prev, next)`. redirectInputsChanged (redirect.dart:47-52) compares runtimeType, role and user.needsEmailVerification, which are all the session inputs redirectFor reads (redirect.dart:24-44). Checked transitions: login and logout and deactivation 401 (SignedIn to SignedOut: type change), startup retry (StartupError to Loading to SignedIn/SignedOut: type change), verify (needsEmailVerification), role change (role). Loading and StartupError both map to splash, so the extra refresh on a type change between them is harmless; an error-only change inside StartupError needs no refresh. prev == null is handled by refreshing. Fix proven real by reverting and restoring (git diff shows only the intended change). flutter analyze: no issues; flutter test: 1061 passed, 0 failed. The integration test now also waits for Save to disappear (profile_flow_test.dart:56-61); not re-run by QA (needs the emulator).
> - **Sign-off:** 
