---
issue_id: "PF-P3-STOR-007"
name: PATCH profile rules
type: Verification
status: Closed
severity: -
module: "STOR"
---
### PATCH /partner/store applies the field rules with bail/string first and ignores other fields.
> [!check]  Detailed Verification
> - **Test Case:** StoreRequest.php:15-24, StoreTest.php:88-151: subset update, trim, empty to null, boundaries (name 2-80, description 500, address 200, phone 7-20 with digits/space/-/leading +, email 120), arrays, ints and booleans for each field (422 not 500), name unique case-insensitively among others, own name allowed.
> - **Result:** Pass; all 422 paths return 422 not 500. is_active, paused_*, user_id, image_path and id in the body are ignored (update($request->validated()) only; Merchant fillable has no paused_*).
> - **Conclusion:** Contract PATCH section implemented (see wishlists 002 and 003 for edge gaps).
