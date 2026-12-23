---
issue_id: "SF-P1-CORE-150"
name: "APP_URL section is correct"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Every file:line and the conclusion of the new APP_URL section in backend/README.md are correct.

**Test case:** Opened each cited line: UserResource.php:24, MerchantBrowse.php:52 (`imageUrl`), PaymentUrls.php:15 and :20, FakeGateway.php:32, PaymentPageController.php:42-43, InviteNotification.php:28 and the ShouldQueue class line, config/mail.php:49, config/filesystems.php:44, e2e/admin/helpers.ts:67 (comment of `toBase`; the code is :68-70) and baseURL 8101. Grepped APP_URL across docker-compose.yml, compose.it.yml and compose.rec.yml, and `route(`, `url(`, `asset(` and `Storage::` across app/.

**Result:** All lines match. No compose file sets APP_URL; `.env.example:5` has localhost:8000. API URLs come from `url()` and `$request->url()`; the only `route()` is the queued invite notification, so the "request host except the invite link" conclusion holds. Nothing reads the `public` disk. The footage.md and app/README.md additions repeat the same fact correctly; no footage or integration spec opens an invite.

**Conclusion:** Pass. The Laravel `SetRequestForConsole` behaviour was taken from framework knowledge, not re-read in vendor/.
