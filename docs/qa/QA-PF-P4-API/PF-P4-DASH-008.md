---
issue_id: "PF-P4-DASH-008"
name: Reviews endpoint
type: Verification
status: Closed
severity: -
module: "DASH"
---
### Newest first by updated_at then id, 20 per page, contract shape, no PII.
> [!check]  Detailed Verification
> - **Test Case:** ReviewsTest (4 cases) and PartnerReviewResource read.
> - **Result:** Fields exactly id, stars, comment, reviewer, food_name, updated_at; reviewer via reviewerName(); email and phone absent from the body; user and food eager loaded (no N+1); trashed food name still shown.
> - **Conclusion:** Verified.
