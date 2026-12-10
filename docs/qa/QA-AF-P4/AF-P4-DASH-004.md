---
issue_id: "AF-P4-DASH-004"
name: Indexes and nav slot not pinned by tests
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### No test asserts the two new order indexes or that the Dashboard is first in the navigation.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** The migration creates orders_paid_at_index (partial, WHERE paid_at IS NOT NULL) and orders_refunded_at_index; checked by hand against pg_indexes, correct. DashboardTest has no assertion for them or for the navigation order.
> - **Root Cause:** Spec items covered by code only.
> - **Impact:** A later migration could drop an index unnoticed; slow range scans only show on large data.
> - **Action Items:**
>   - [ ] `Backend`: Optional Pest check on pg_indexes.
>   - [ ] `Frontend`: None.
