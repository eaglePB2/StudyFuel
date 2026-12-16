---
issue_id: "SF-P1-CORE-056"
name: Student screens and launcher assets are untouched
type: Verification
status: Closed
module: "CORE"
---
### Student role must not get the violet theme; launcher icon and assets unchanged.
> [!check]  Detailed Verification
> - **Test Case:** `git diff 4d31ec5..HEAD -- app/android app/assets app/ios` is empty. Read `app/lib/app.dart:17,36-39` and `partner_theme_scope.dart:21-27`. The scope is `partner: role == UserRole.merchant`. When false it returns `Theme(data: ambient)`, so a `Theme` is built in both cases and the navigator stays at the same tree position. Test `partner_theme_test.dart` checks `partner=false` gives `SfColors.light` / `dark` (4 pumps pass). The only other lib change is the rename `brandBlue` to `accent` (`sf_form_scaffold.dart:93`, same colour value for students).
> - **Result:** Students see the same colours as before. Light or dark follows the ambient theme.
> - **Conclusion:** Verified. See SF-P1-CORE-052 for the missing remount test.
