---
issue_id: "QA-PF-P4-DASH-104"
name: Deltas and money follow the spec
type: Verification
status: Closed
module: "DASH"
---
### SalesDelta.of, nullableDelta, ratingDelta and SfPrice.format(grouped) read line by line against App notes and Definitions (sales_delta.dart:14-57, sf_price.dart); sales_data_test cases for up/down/New/No change, null average, 123456789 sen.
> [!check]  Detailed Verification
> - **Test Case:** Percent is integer math rounded half up (diff*200+prev)~/(2*prev); previous 0 with current above 0 is New; equal is No change; labels yesterday / previous 7 days / previous 30 days; arrow plus text in SfDelta, no colour-only signal; money formatted from int sen as RM 1,845.00 with no double. Doubles appear only for chart bar height and the 1-decimal rating average (compared in tenths).
> - **Result:** Conforms.
> - **Conclusion:** 
