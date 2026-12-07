---
issue_id: "AF-P2-SHOP-003"
name: Store banner tests miss two cases
type: Wishlist
status: Open
severity: Low
module: "SHOP"
---
### Only the inactive-with-reason banner is tested.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage
> - **Observation:** app/test/features/merchant_store/store_form_test.dart covers isActive:false plus reason. Not covered: adminHidden set while isActive is true (the new condition in store_form.dart:203), empty reason ('Your stall is hidden by an admin' with no colon), and no banner when visible.
> - **Root Cause:** New branch (store.adminHidden != null) and PartnerStoreMessages.hiddenBanner empty-reason path have no test.
> - **Impact:** A regression in either branch would pass the suite.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add three small widget tests.
