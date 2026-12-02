---
issue_id: "SF-P6-PROF-008"
name: GET /me/stats verified
type: Verification
status: Closed
module: "PROF"
---
### Stats are student only and count only the student's own collected orders.
> [!check]  Detailed Verification
> - **Test Case:** ProfileController.php:31-39, StatsTest.php, routes/api.php:59-65: counts own collected orders only (other statuses and another student's order excluded); member_since `2026-11-28T10:00:00+08:00` from a UTC 02:00 created_at; follows `studyfuel.timezone`; zero for a new unverified student; merchant and admin get 403 `forbidden`; 401 and 403 `account_deactivated`. Route group uses `auth:sanctum` + `active`, no `verified` middleware.
> - **Result:** Pass.
> - **Conclusion:** Matches the contract.
