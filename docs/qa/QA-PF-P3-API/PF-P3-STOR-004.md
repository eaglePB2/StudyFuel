---
issue_id: "PF-P3-STOR-004"
name: Sibling API docs not updated
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### docs/api/browse-v1.md and docs/api/checkout-v1.md still describe the old behaviour.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Documentation drift (Should-fix, non-blocking)
> - **Observation:** grep for paused and merchant_paused in browse-v1.md and checkout-v1.md finds nothing. checkout-v1.md:32 still says open now = merchant_closed only, and :63 lists blocking as null, merchant_unavailable, merchant_closed, closing_soon (no merchant_paused). MerchantSummary in browse-v1.md has no is_paused or paused_until. partner-store-v1.md only describes the delta.
> - **Root Cause:** The change landed in code and in the new contract, not in the base contracts the app and tests also read.
> - **Impact:** A reader of checkout-v1.md alone would not handle merchant_paused; the app team could miss it.
> - **Action Items:**
>   - [ ] `Backend`: None in code. Doc owner: add merchant_paused to the checkout-v1.md blocking list and precedence table, and is_paused and paused_until to MerchantSummary in browse-v1.md.
>   - [ ] `Frontend`: None
