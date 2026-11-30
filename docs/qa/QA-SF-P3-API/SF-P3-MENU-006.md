---
issue_id: "SF-P3-MENU-006"
name: Access middleware on all routes
type: Verification
status: Closed
module: "MENU"
---
### All five browse routes require a token, an active account and a verified email, and every role may read.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Browse/AccessTest.php (5 endpoints x 401, 403 unverified, 403 deactivated; 3 roles); backend/routes/api.php:31-37 read.
> - **Result:** 401 unauthenticated, 403 email_unverified and 403 account_deactivated on each endpoint; student, merchant and admin all get 200. Unknown /api routes and non-numeric ids return the JSON not_found shape (backend/bootstrap/app.php:33-38).
> - **Conclusion:** Meets docs/api/browse-v1.md:6.
