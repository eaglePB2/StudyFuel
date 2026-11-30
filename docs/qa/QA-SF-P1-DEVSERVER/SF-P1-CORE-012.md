---
issue_id: "SF-P1-CORE-012"
name: Test helpers leak global state
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### helpers.dart sets a global test flag and uses an HTTP client with no timeout.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test helper robustness / refactoring
> - **Observation:** (1) app/integration_test/support/helpers.dart `tapOn` sets `WidgetController.hitTestWarningShouldBeFatal = true` on every call and never restores it; the flag is static and stays on for the rest of the test run. (2) `getJson` (helpers.dart:20-33) creates an `HttpClient` with no connection or response timeout; a hung Mailpit blocks inside `awaitCode`, whose 20 s deadline is only checked between requests. (3) app/integration_test/auth_flow_test.dart still inlines the register steps that `registerFreshStudent` (helpers.dart:150) now holds, so the register flow exists twice.
> - **Root Cause:** Helpers were extracted from one test and shared with a second without a pass for side effects.
> - **Impact:** Low: a hung Mailpit shows as a stuck test rather than a clear timeout; the register flow can drift between the two copies.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Set the flag once in `main()` of each test (or restore it in a `tearDown`); add `.timeout(...)` to the Mailpit request in `getJson`; have auth_flow_test.dart call a variant of `registerFreshStudent` that returns the code-entry step so both tests share it.
