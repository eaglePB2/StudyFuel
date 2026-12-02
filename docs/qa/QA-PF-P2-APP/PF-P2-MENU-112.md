---
issue_id: "PF-P2-MENU-112"
name: Create then image upload; no duplicate create on retry
type: Verification
status: Closed
module: "MENU"
---
### The photo step follows the create, and a photo failure keeps the form on the saved id.
> [!check]  Detailed Verification
> - **Test Case:** Read food_save.dart:162-191 and food_form.dart:151-194; ran the photo group in food_form_test.dart and the saveFood tests.
> - **Result:** Create returns the id, then uploadImage(food.id) (order test: create, upload 101). If the upload or the remove fails, FoodSavedNoPhoto sets _id, so the next Save uses PATCH, never POST (test 'upload fails after create: form stays, Save retries'). A rejected photo shows the server reason from errors.image. Remove photo calls DELETE only when the food had an image. Not covered: a create whose response is lost on the network is retried as a new create and fails on the unique name (acceptable).
> - **Conclusion:** Works.
