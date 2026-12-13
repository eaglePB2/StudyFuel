---
issue_id: "SF-P1-CORE-041"
name: Tab or newline in search now 422
type: Wishlist
status: Closed
severity: Low
module: "CORE"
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

> [!check] 2026-12-13 Re-Audit
> - **Status:** Fixed
> - **Resolution:** cd5e9c4: FoodIndexRequest.php:22 uses `NoControlCharacters(allowNewlines: true)`; Browse/FoodController.php:20 turns each tab, CR and LF into a space before `trim`, then the existing ilike search runs (same path as typed spaces; inner whitespace is not collapsed, as before). NUL, bell and DEL still give 422 (ControlCharactersTest.php, 3-row dataset). Tab, CR, LF and leading/trailing whitespace return the same ids as 'nasi lemak' (4-row dataset). A whitespace-only q still lists everything (FoodsTest.php:89, now also true for a tab-only q by the same trim). docs/api/browse-v1.md:57 matches. Other stored fields keep the strict rule (FoodRequest.php:19, StoreRequest.php:17,19, RegisterRequest.php:26, UpdateProfileRequest.php:22). Tests: ControlCharactersTest 21 passed (90 assertions); tests/Feature/Browse 97 passed (318 assertions). Note: the merchant app's own search box (Partner/FoodIndexRequest.php:14) still rejects a pasted tab; that duplicate is already tracked in SF-P1-CORE-038.
> - **Sign-off:** 
