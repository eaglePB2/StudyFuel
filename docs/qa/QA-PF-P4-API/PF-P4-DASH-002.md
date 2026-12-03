---
issue_id: "PF-P4-DASH-002"
name: Export holds whole window in memory
type: Wishlist
status: Open
severity: Low
module: "DASH"
---
### The CSV export loads every order and line of the window with get() before writing.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Known debt (shortcut: comment)
> - **Observation:** backend/app/Http/Controllers/Partner/PartnerDashboardController.php:35 carries a shortcut: comment naming the limit (30 days of one stall).
> - **Root Cause:** Fine at campus-stall volume (hundreds of rows). Memory grows linearly if a stall reaches tens of thousands of lines in 30 days.
> - **Impact:** Logged from ponytail-debt; no action needed now. Revisit if stall volume grows.
> - **Action Items:**
>   - [ ] `Backend`: Switch exportOrders() to lazyById/cursor with chunked eager loading if a stall outgrows the limit.
>   - [ ] `Frontend`: None
