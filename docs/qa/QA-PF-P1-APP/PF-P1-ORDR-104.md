---
issue_id: "PF-P1-ORDR-104"
name: Alert only sees loaded pages
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### A new order on an unloaded page 2 is never alerted, and a handover can move a paid order from page 2 to page 1 so it alerts as new (the known limitation).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Known limitation / alert accuracy
> - **Observation:** new_order_alert.dart:75-88 diffs paid ids of the loaded pages only; the list is 20 per page, oldest first (partner_orders_providers.dart:24), so new orders land last. After a handover, handover_submit.dart:25 invalidates the list and the page-1 refetch can include a previously hidden paid id that is not in _baseline.
> - **Root Cause:** The alert is derived from the paged list, not from a separate count or newest-first request.
> - **Impact:** Only matters above 20 active orders: a late order can be missed, or a false 'New order' can ring after a handover.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: If stalls can exceed 20 active orders, ask the backend for a paid-order id list or count (or load all active pages) and diff that.
