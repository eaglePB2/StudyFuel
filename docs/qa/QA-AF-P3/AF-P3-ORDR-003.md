---
issue_id: "AF-P3-ORDR-003"
name: Profile and student counts drop refunded orders
type: Wishlist
status: Closed
severity: Low
module: "ORDR"
---
### A collected order that is later refunded leaves the student's orders_collected count.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Behaviour note
> - **Observation:** ProfileController.php:39 and StudentResource.php:39 count status collected only. Listed in docs/admin/af-p3-notes.md (deviation) and consistent with profile-v1.md:63, but the spec does not decide it.
> - **Root Cause:** Refunded is a separate final status; the pickup is not kept anywhere.
> - **Impact:** The student's profile number can go down after a refund. Arguably right (the food was bad), arguably not (they did collect it).
> - **Action Items:**
>   - [ ] `Backend`: Product owner to confirm; if wanted, count status in (collected, refunded) with collected_at not null.
>   - [ ] `Frontend`: None.

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Product owner chose option B on 2026-12-13: "Orders collected" counts real pickups. One rule, `Order::scopePickedUp()` (backend/app/Models/Order.php:123-128): status `collected`, or `refunded` with `collected_at` not null. Used by ProfileController.php:41 (`/me/stats`) and StudentResource.php:39 (`collected_orders_count`, which feeds the table, infolist and CSV at StudentResource.php:51,81,96). Refund keeps `collected_at` (Refunds.php:54 updates status, refunded_at, refund_reason only), so a refunded-after-pickup order stays counted and a refunded-before-pickup one does not. Docs: docs/api/profile-v1.md:63, docs/admin/af-p3-notes.md:31. Tests: backend/tests/Feature/Profile/StatsTest.php:19-30 and backend/tests/Feature/Admin/StudentTest.php:69-80 cover collected, refunded with and without `collected_at`, and paid/preparing/ready; 110 passed, 0 failed (Profile, StudentTest, CsvExportTest).
> - **Sign-off:** 
