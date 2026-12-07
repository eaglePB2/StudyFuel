---
issue_id: "AF-P2-RATE-004"
name: Dimmed review check is weak
type: Wishlist
status: Open
severity: Low
module: "RATE"
---
### Review tile test only asserts the colour is not null.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test quality
> - **Observation:** app/test/core/components/sf_review_tile_test.dart (hidden case) asserts style?.color isNotNull; it does not compare against the visible tile or check the reason is absent when empty.
> - **Root Cause:** Assertion does not fail if the dim colour is wrong or equals the normal colour. The screen-level test in partner_reviews_screen_test.dart does compare, so risk is small.
> - **Impact:** Duplicate coverage is shallow at component level.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Compare against a non-hidden tile's colour and add an empty-reason case.
