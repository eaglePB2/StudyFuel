---
issue_id: "AF-P3-ORDR-004"
name: Student active list not filtered
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### The student Active list trusts the API to exclude refunded orders, unlike the partner queue, and the Refunded-in-History test does not cover the Active side.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Consistency / test gap
> - **Observation:** app/lib/features/merchant_orders/providers/partner_orders_providers.dart:30-32 drops refunded rows from the partner active feed. No equivalent for the student list (app/lib/features/orders/data/orders_repository.dart:36-46); a refunded row returned under scope=active would show in Active and be polled. The new student test (orders_screen_test.dart, "a refunded order sits in History") only returns an empty active list. Separately, the partner filter line is over 80 columns (partner_orders_providers.dart:31) and unformatted by dart format.
> - **Root Cause:** The defensive filter was applied on one side only.
> - **Impact:** Harmless while the API honours the contract; inconsistent defence.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Either filter refunded out of the active scope in the student repository too, or note the contract reliance; run dart format on partner_orders_providers.dart.
