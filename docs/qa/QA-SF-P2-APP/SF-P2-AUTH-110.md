---
issue_id: "SF-P2-AUTH-110"
name: Dev role picker fully removed
type: Verification
status: Closed
module: "AUTH"
---
### No trace of the dev role picker remains.
> [!check]  Detailed Verification
> - **Test Case:** Grepped lib, test, widgetbook and README for DevRole, role_picker, switchRole and DEV_; checked git status for the deleted files.
> - **Result:** No matches. login_placeholder_screen, dev_role_picker_screen, dev_switch_role_tile and dev_role_picker_test are deleted; routes, profile and orders screens no longer reference them.
> - **Conclusion:** Removed completely.
