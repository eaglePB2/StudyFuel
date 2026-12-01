---
issue_id: "SF-P5-FOOD-109"
name: Reviews sit at the end of the food page
type: Wishlist
status: Open
severity: Low
module: "FOOD"
---
### Known deviation judged acceptable: Reviews come after tags, not under the rating badge, so they are easy to miss.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / layout (builder deviation)
> - **Observation:** food_details_body.dart:72-73 appends FoodReviewsSection last. The Add to cart bar is fixed, so ordering is not blocked, and price and tags stay high on the page. The section loads and fails on its own (food_reviews_section.dart:91-101). It also imports clockProvider from the checkout notifier file (food_reviews_section.dart:5, food_reviews_screen.dart:6), a cross-feature dependency for a clock.
> - **Root Cause:** Layout choice; the shared clock lives in the checkout feature.
> - **Impact:** Students may not scroll to reviews. No functional harm.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Accepted for P5. Optionally let the rating badge open See all reviews, and move clockProvider to core.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 
