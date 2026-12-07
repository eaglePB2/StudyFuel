---
issue_id: "AF-P2-FAQ-002"
name: Cache write failure hides good FAQ
type: Wishlist
status: Open
severity: Low
module: "FAQ"
---
### A failed shared_preferences write turns a good response into an error.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Robustness
> - **Observation:** app/lib/features/profile/data/faq_repository.dart:47-55: setString sits in the same try as parsing, so a write failure throws ApiUnknownException after a valid 200. With no cached copy the screen shows the error and Retry instead of the FAQ.
> - **Root Cause:** Cache write and response parsing share one try/catch.
> - **Impact:** Rare (storage full or prefs error), but the user loses content they already downloaded.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Parse in the try, then write the cache in its own try that ignores failure; add a test with a throwing prefs fake.
