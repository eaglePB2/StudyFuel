---
issue_id: "SF-P1-CORE-197"
name: "Auth, admin and invite claims match code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The claims about auth, the admin panel and invites match the code and specs.

**Test case:** Read config/sanctum.php, RegisterRequest, studyfuel.php, bootstrap/app.php, routes/api.php, EnsureEmailIsVerified, AdminPolicy, User::canAccessPanel, AdminPanelProvider, config/auth.php, Accounts, InviteController, MakeAdmin and the seeder against 0002, 0004 and 0006.

**Result:** Token expiry 43200 minutes; empty default domain list; exact domain match; middleware stack; JSON 403 email_unverified; canAccessPanel rule; Filament ^5.12; `invites` broker with 4320 minutes and 60 s throttle; 64-character random password; dummy hash; token deletion on success; /admin/login redirect; Mailpit; ADMIN_DEMO_PASSWORD skip: all match.

**Conclusion:** Verified, apart from SF-P1-CORE-186 (wrong file link).
