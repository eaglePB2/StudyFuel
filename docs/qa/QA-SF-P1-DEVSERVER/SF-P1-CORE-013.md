---
issue_id: "SF-P1-CORE-013"
name: typeInto taps a field behind a transition
type: Bug
status: Closed
severity: Medium
module: "CORE"
---
### `typeInto` now taps each field with fatal hit-test warnings, and on auth run 3 of 3 that tap missed the Password field and aborted the test.
> [!bug]  Detailed Bug Anatomy
> - **Issue Classification:** Test helper race (new code in this diff). App/test side, not infra: build, install and launch all succeeded.
> - **Observation:** auth_flow_test.dart run 3 failed at auth_flow_test.dart:33 (`typeInto(... sfField('Password') ...)`) with "Finder specifies a widget that would not receive pointer events ... Offset(205.7, 587.3)". The hit-test list contains `RenderIgnorePointer`, `RenderAbsorbPointer` and `_RenderSnapshotWidget`/`RenderAnimatedOpacity` entries, so a route/animation layer was still on top of the field. The previous helper (`_type` at HEAD) used `enterText` only and never hit-tested, so this failure mode is new.
> - **Evidence:** ![[evidence/it-auth_3.log.txt]] Command: `flutter test integration_test/auth_flow_test.dart -d emulator-5554` (cold-booted Pixel_10, load average 4.5). Failed 1 of 3 auth runs; runs 1 and 2 got past this line.
> - **Root Cause:** app/integration_test/support/helpers.dart:111-119 does `ensureVisible`, one `pump()`, tap, with only a fixed 300 ms pump and no check that the field is hit-testable. `pumpUntilFound('Create your account')` (auth_flow_test.dart:28) returns as soon as the heading exists, which can be while the page transition is still running. `tapOn` sets `hitTestWarningShouldBeFatal = true` (helpers.dart:132) globally, so any miss aborts.
> - **Impact:** Roughly one auth run in three fails for a reason unrelated to the app, so a red run cannot be trusted as a regression signal.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: In `typeInto`, poll until the field is hit-testable (`field.hitTestable()` evaluates non-empty) with a deadline and a clear error, instead of a fixed 300 ms pump. Do not wrap the tap in a retry.

> [!check] 2026-11-30 Re-Audit
> - **Status:** Fixed
> - **Resolution:** app/integration_test/support/helpers.dart:112-126 adds `pumpUntilHittable` (waits for the finder, `ensureVisible`, polls `hitTestable()` every 100 ms for 10 s, throws "Not hittable"); `typeInto` (helpers.dart:129) and `tapOn` (helpers.dart:149) use it. No retry wrapper. Emulator: 3 of 3 auth runs and 3 of 3 browse runs passed (see SF-P1-CORE-025).
> - **Sign-off:** 
