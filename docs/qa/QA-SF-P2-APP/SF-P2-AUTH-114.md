---
issue_id: "SF-P2-AUTH-114"
name: A11y basics on new components
type: Verification
status: Closed
module: "AUTH"
---
### Banner and code input use icon plus text, live region and 48dp+ targets.
> [!check]  Detailed Verification
> - **Test Case:** Read SfInlineBanner, SfCodeInput and error display for icon plus text, live region and touch height.
> - **Result:** Banner uses icon plus text and a live region (sf_inline_banner.dart:46-48); code cells have minHeight 56 dp; error state shows SfFieldError with a message, not colour alone; no green text. Only the screen-reader gap in item 03 remains.
> - **Conclusion:** Passes apart from item 03.
