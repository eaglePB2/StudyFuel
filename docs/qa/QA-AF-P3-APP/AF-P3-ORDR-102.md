---
issue_id: "AF-P3-ORDR-102"
name: Student refunded detail
type: Verification
status: Closed
module: "ORDR"
---
### A refunded order shows the notice with date and reason, with no QR, no Progress, no ready estimate.
> [!check]  Detailed Verification
> - **Test Case:** order_details_screen_test.dart "refunded: notice with date and reason, no QR, ..." feeding pickup_token 'leak'; asserts exact text "Refunded on {date}: {reason}", badge text and icon, no SfQrPanel, no Progress, no Ready around.
> - **Result:** Pass. order_details_body.dart:101-109 builds the banner; the QR requires isActive (line 124) and a token. A missing reason drops the colon part (line 105). The date uses dateLabel (orders_format.dart:10-11) in the device zone, the same call the old Collected label used.
> - **Conclusion:** Spec met for QR and notice. The rate-button half of the test is vacuous (see AF-P3-ORDR-001).
