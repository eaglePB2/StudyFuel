---
issue_id: "SF-P6-PROF-102"
name: Edit profile skips session update
type: Bug
status: Closed
severity: Medium
module: "PROF"
---
### Leaving Edit profile while a save is in flight throws an unhandled StateError and the session keeps the old name and phone although the server saved them.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** State handling / async after dispose
> - **Observation:** edit_profile_screen.dart:190 calls ref.read(sessionProvider.notifier).updateUser(user) after the awaited PATCH and before the mounted check at :191. Going back during the request unmounts the screen; ref.read then throws StateError (flutter_riverpod 3.5.0 consumer.dart:469-475). The catch at :196 only handles ApiException, so the error escapes as an unhandled async error (finally at :204 still runs).
> - **Evidence:** Static trace plus the Riverpod source. Not executed: QA may not add tests to app/test. edit_profile_screen_test.dart has no leave-while-saving case. Double-tap on Save is guarded (:177, verified).
> - **Root Cause:** Same pattern as SF-P6-PROF-101: ref used after an await without a mounted check.
> - **Impact:** Profile and every screen reading the session show the old name until the next /me. The unhandled error reaches the global error handler and logs.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Read sessionProvider.notifier before the await and call updateUser on that local; keep the mounted check for the snackbar and pop only. Add a test that pops the page while the PATCH future is pending.

> [!check] 2026-12-02 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** edit_profile_screen.dart:65-73 reads the session notifier before the await and calls session.updateUser(user) before the mounted check, so leaving mid-save still updates name and phone and no StateError is thrown. Regression test "leaving mid-save still updates the session name and phone" (edit_profile_screen_test.dart) was proven real: it fails with the fix reverted and passes restored. No new regression found.
> - **Sign-off:** 
