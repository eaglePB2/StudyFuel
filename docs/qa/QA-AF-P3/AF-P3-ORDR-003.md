---
issue_id: "AF-P3-ORDR-003"
name: Profile and student counts drop refunded orders
type: Wishlist
status: Open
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
