---
issue_id: "QA-SF-P1-SWEEP3-P10"
name: Tab or newline in search now 422
type: Wishlist
status: Open
severity: Low
module: "SRCH"
---
### The app search box sends pasted tabs as they are, so browse q now answers 422 and the screen shows its error view instead of results.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Client and server behaviour mismatch
> - **Observation:** FoodIndexRequest.php:22 now refuses control characters in q. app browse_repository.dart:41 trims the text but does not strip inner tabs; search_screen.dart:87-89 limits length only. A pasted 'nasi<TAB>lemak' (a single-line TextField removes newlines but not tabs) gives 422, and search_notifier.dart:128-132 turns it into the generic error state. The app sends no other control characters. No client was broken for normal typing; leading and trailing whitespace is trimmed by the server and still works.
> - **Root Cause:** The server became stricter; the app has no matching input filter.
> - **Impact:** Low: rare paste case, user sees a retry screen.
> - **Action Items:**
>   - [ ] `Backend`: None (the 422 is the documented behaviour, browse-v1.md:57).
>   - [ ] `Frontend`: Strip control characters (or collapse tabs to a space) before sending q, in browse_repository.dart:41.
