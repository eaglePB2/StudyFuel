---
issue_id: "SF-P3-MENU-010"
name: Popular tags count visible foods only
type: Verification
status: Closed
module: "MENU"
---
### GET /tags/popular returns the top 10 by visible food count, ties by name, with no inactive leaks.
> [!check]  Detailed Verification
> - **Test Case:** tests/Feature/Browse/PopularTagsTest.php; code read of backend/app/Http/Controllers/Browse/TagController.php.
> - **Result:** Counts use distinct foods joined to active foods and active merchants; tags used only by inactive food or shops disappear and a hidden shop's use of a shared tag is not counted; limit 10; food_count is an int; empty list when nothing is tagged.
> - **Conclusion:** Meets docs/api/browse-v1.md:69-70.
