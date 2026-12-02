---
issue_id: "PF-P1-PROF-101"
name: Merchant profile is role-aware
type: Verification
status: Closed
module: "PROF"
---
### A merchant sees no stats or FAQ, uses merchant routes and can log out; student unchanged.
> [!check]  Detailed Verification
> - **Test Case:** Read profile_screen.dart:21-85, profile_header.dart, app_router.dart:149-160 and routes.dart; tests merchant_profile_test.dart:20-80 plus the existing student profile tests.
> - **Result:** Merchant hides the stats line and its request and the FAQ row; edit and password push /merchant/profile/edit and /password (under the merchant prefix, so redirectFor allows them); pull to refresh asks for no stats; Log out calls sessionProvider.logout and the redirect returns to login. Student behaviour and routes unchanged.
> - **Conclusion:** Correct.
