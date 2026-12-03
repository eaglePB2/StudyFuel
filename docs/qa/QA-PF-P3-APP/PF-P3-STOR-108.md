---
issue_id: "PF-P3-STOR-108"
name: Store form rules and 422 mapping
type: Verification
status: Closed
module: "STOR"
---
### Store form rules match the contract and 422 field errors land under the matching field.
> [!check]  Detailed Verification
> - **Test Case:** Compared store_validators.dart and store_form.dart with partner-store-v1.md PATCH table; ran store_form_test.dart (rules, trimmed save, empty to null, 422 mapping, unknown-field banner, network failure, photo upload and removal).
> - **Result:** name 2-80 trimmed; description max 500; address max 200; phone digits/space/-/leading + and 7-20; email valid and max 120. Empty optional fields are sent as null. applyApiError maps name, description, address, phone, email; unknown 422 keys become the banner. Save is enabled only when dirty. Photo reuses SfPhotoSheet and FoodPhotoField. The 'hidden by an admin' warning shows only when is_active is false.
> - **Conclusion:** Correct. Minor note: no discard prompt, because the form lives in a tab that stays alive (documented in store_form.dart:20-23).
