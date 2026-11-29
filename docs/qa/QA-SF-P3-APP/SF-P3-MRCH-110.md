---
issue_id: "SF-P3-MRCH-110"
name: Merchant page shows server state only
type: Verification
status: Closed
module: "MRCH"
---
### The merchant page shows only what the server sent.
> [!check]  Detailed Verification
> - **Test Case:** Read merchant_details_screen.dart, merchant_details_body.dart, hours_rows.dart, merchant_foods_section.dart and merchant_details_screen_test.dart.
> - **Result:** Tags, open/closed pill from is_open_now, open days only with a break line, contact rows, foods via merchant_id, sort=name, per_page=50 in an independent section. The app never works out the day or the open state. 404 and non-numeric id show the friendly state; other errors show a typed error with retry.
> - **Conclusion:** Meets the Merchant details requirements.
