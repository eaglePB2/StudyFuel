---
issue_id: "QA-SF-P4-10"
name: Empty pause minutes is 422
type: Verification
status: Closed
module: "STOR"
---
### minutes "" is rejected, null still pauses, no other route affected.
> [!check]  Detailed Verification
> - **Test Case:** Read StorePauseRequest.php and bootstrap/app.php:25; ran StoreTest pause cases.
> - **Result:** Pass. The conversion exception matches only api/v1/partner/store/pause (POST pause; DELETE resume has no body), TrimStrings still runs, "" reaches after() and fails with a minutes error; null passes (present, nullable). Every other route keeps empty-string-to-null.
> - **Conclusion:** Fixed.
