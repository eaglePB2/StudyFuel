---
issue_id: "PF-P2-MENU-006"
name: Access and scoping
type: Verification
status: Closed
module: "MENU"
---
### Every rule in the Access section holds, including 404 for another shop's or a deleted food.
> [!check]  Detailed Verification
> - **Test Case:** MenuAccessTest.php: 8 endpoints x (no token 401; student and admin 403; merchant without shop 403; unverified; deactivated); another shop's and a deleted food give 404 not_found on show, patch, delete, image, image delete; a deactivated shop can still patch.
> - **Result:** All pass. Routes at routes/api.php:62-75 sit behind auth:sanctum, active, verified, merchant, and every lookup goes through merchant->foods() (PartnerFoodController.php:123).
> - **Conclusion:** Matches contract.
