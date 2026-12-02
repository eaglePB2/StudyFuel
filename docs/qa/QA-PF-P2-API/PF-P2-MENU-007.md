---
issue_id: "PF-P2-MENU-007"
name: Validation and tag normalisation
type: Verification
status: Closed
module: "MENU"
---
### Boundaries and tags: name 2-80 and unique case-insensitively per shop, price 10-100000, stock 0-9999, strict ints and bool, description 500 with empty to null, tags max 5.
> [!check]  Detailed Verification
> - **Test Case:** MenuCrudTest.php boundary datasets; tags.N index test (symbol, hyphen, accent, 1 and 25 chars, blank, number, array item); dedupe, reuse by slug, [] clears, absent leaves tags, no tag created on failed validation.
> - **Result:** All pass. Errors key to the original tags.N index (FoodRequest.php:24,49-56). Only exception: the non-string name case (PF-P2-MENU-001).
> - **Conclusion:** Contract met apart from MENU-001.
