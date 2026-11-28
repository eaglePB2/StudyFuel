---
issue_id: "QA-SF-P1-APP-03"
name: Dev picker compiled into release
type: Wishlist
status: Closed
severity: Medium
module: "CORE"
---
### SF-P1-CORE-003: The dev role picker route is always registered, and the release path is only tested through the pure redirect function.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Defence in depth / test coverage
> - **Observation:** `app/lib/core/router/app_router.dart:39-42` registers `Routes.dev` unconditionally. It is unreachable in release because `redirectFor` (`app/lib/core/router/redirect.dart:14-16`) sends signed-out users to `/login` when `kEnableDevRolePicker` is false, and `signInAs` is only called from the picker. `app/test/core/router/router_test.dart:25-50` covers `dev: false` only for the pure function. The full app is never pumped with the picker disabled, because the flag is a const.
> - **Root Cause:** The flag is a compile-time const read inside the router, and the picker route is not gated at definition level.
> - **Impact:** No functional leak today. `SessionNotifier.signInAs(UserRole)` stays in the release binary, so future code reaching it would rely on the redirect alone.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Wrap the dev GoRoute in `if (kEnableDevRolePicker)` so it can be tree-shaken. Inject the flag via a provider so one widget test can pump the app with it off and assert `/login`.

> [!check] 2026-11-28 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Dev route is registered only when devPickerEnabledProvider is true (app/lib/core/router/app_router.dart:25-48); new test app/test/core/router/router_test.dart:126-156 confirms /login lands and /dev shows no picker when disabled.
> - **Sign-off:** 
