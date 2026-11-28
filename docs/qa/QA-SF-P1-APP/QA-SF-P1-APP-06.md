---
issue_id: "QA-SF-P1-APP-06"
name: Role redirect and release picker
type: Verification
status: Closed
module: "CORE"
---
### SF-P1-CORE-006: Role-based redirects keep students out of merchant routes, and a signed-out release build lands on /login.
> [!check]  Detailed Verification
> - **Test Case:** Read `app/lib/core/router/redirect.dart:8-27`, `app/lib/core/config/app_config.dart:12-13` and `router_test.dart`. Checked student, merchant, admin and signed-out, with the picker on and off.
> - **Result:** Student is confined to /student, merchant to /merchant, admin to /admin, and signed-out goes to /dev when enabled or /login otherwise. `/dev` redirects to `/login` when disabled, and `kEnableDevRolePicker = kDebugMode || DEV_ROLE_PICKER` defaults to false in release. DevSwitchRoleTile hides itself when disabled (`dev_switch_role_tile.dart:12`).
> - **Conclusion:** App-side gating is correct. See SF-P1-CORE-003 for hardening.
