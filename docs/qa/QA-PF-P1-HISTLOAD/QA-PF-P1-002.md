---
issue_id: "PF-P1-ORDR-002"
name: Stretch fix covers all PagedListView users
type: Verification
status: Closed
module: "ORDR"
---
### The stretch change in the shared skeleton does not break the other PagedListView users.
> [!check]  Detailed Verification
> - **Test Case:** partner_reviews_screen.dart:24 and food_reviews_screen.dart:47 reuse PagedListView; the stretch is only inside _Skeleton's Column (paged_list_view.dart:140), which sits in a SingleChildScrollView with bounded width. Ran test/features/merchant_sales and test/features/orders.
> - **Result:** 301 tests passed incl. review screens and 1.3x/2.0x text layouts.
> - **Conclusion:** No regression; skeletons now actually fill width.
