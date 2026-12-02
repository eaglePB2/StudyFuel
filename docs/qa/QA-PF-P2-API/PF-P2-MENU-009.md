---
issue_id: "PF-P2-MENU-009"
name: Soft delete: withTrashed paths and filtered raw queries
type: Verification
status: Closed
module: "MENU"
---
### Deleted foods vanish from Browse but old orders, capture and ratings keep working.
> [!check]  Detailed Verification
> - **Test Case:** MenuSoftDeleteTest.php: capture of a deleted food succeeds with stock and fails out_of_stock without; quote gives 'unavailable'; rating a collected line of a deleted food recomputes the trashed row; old order readable; Browse foods, search, popular tags, merchant tags and reviews (404) hide it. Code: withTrashed at OrderController.php:111, RatingController.php:40,49, OrderItem.php:35; whereNull('foods.deleted_at') at TagController.php:19 and MerchantBrowse.php:33. A grep of app/ found no other food load that needs it (CheckoutQuoter and FoodController::visible correctly use the scope).
> - **Result:** All pass.
> - **Conclusion:** No missed loads found.
