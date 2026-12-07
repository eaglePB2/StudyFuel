---
issue_id: "AF-P2-FOOD-102"
name: Ratings cache and one moderation service
type: Verification
status: Closed
module: "FOOD"
---
### Food::refreshRating() is the single recompute and Moderation serves shops, foods and reviews.
> [!check]  Detailed Verification
> - **Test Case:** Read Food.php:48-56, RatingController.php:40-49, Moderation.php, ModerationActions.php; ModerationTest.php.
> - **Result:** Student rating write and admin hide/unhide call refreshRating inside one transaction after locking the food first (same lock order). Reason 5 to 300 enforced in service and form; state, audit and mail in one transaction; mail only when ticked and partner Active, no admin identity (CatalogueModerated.php); removed foods refused; already hidden refused; audit actions shop.hidden/listed, food.hidden/restored, review.hidden/unhidden.
> - **Conclusion:** Spec points met. 'List again' refused for a deactivated partner with 'Reactivate the partner first.'
