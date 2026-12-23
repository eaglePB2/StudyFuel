---
issue_id: "SF-P1-CORE-118"
name: "Test fixes keep their assertions"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The test changes fix races without weakening any assertion.

**Test case:** Read the diff of `partner_menu_flow_test.dart`, `partner_store_flow_test.dart`, `helpers.dart` and the four renamed-import tests.

**Result:** `partner_menu_flow`: still asserts `Off menu` appears and goes, the Low badge goes, and `Hidden by admin` on `Kopi O`; the added `_enabledSwitch` wait and `scrollUntilVisible` only wait for the app's own state (the row switch is disabled while the PATCH is in flight). `partner_store_flow`: the cleanup try/catch runs in `finally` and prints instead of throwing, so the original failure is no longer masked; the test body assertions are untouched. `helpers.dart`: `pumpUntilFound` now throws the same message through `_onScreen()`. The other four files only rename the page class and update comments. See also SF-P1-CORE-114 for the hittable helper.

**Conclusion:** Pass. Builder's 22/22 PASS over two passes (`run5.log`, 1088-1110) accepted, not rerun (no emulator, per brief).
