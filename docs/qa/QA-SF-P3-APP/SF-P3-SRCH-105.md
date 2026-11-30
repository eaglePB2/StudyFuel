---
issue_id: "SF-P3-SRCH-105"
name: Clear filters shown with nothing to clear
type: Wishlist
status: Open
severity: Low
module: "SRCH"
---
### The no-results state offers Clear filters even when no word or tag is set.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX copy
> - **Observation:** app/lib/features/browse/search_screen.dart:106-112 always shows 'No food found / Try a different word or fewer tags' with Clear filters, also for an empty catalogue.
> - **Root Cause:** One empty state for both cases.
> - **Impact:** Confusing for the empty-catalogue case; the button does nothing useful.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Show 'No food yet' without the action when query and tags are empty.
