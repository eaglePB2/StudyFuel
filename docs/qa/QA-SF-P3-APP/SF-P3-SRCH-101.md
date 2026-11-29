---
issue_id: "SF-P3-SRCH-101"
name: Search box has no length cap
type: Wishlist
status: Open
severity: Medium
module: "SRCH"
---
### The search box accepts more than the 100 characters the API allows.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX / contract
> - **Observation:** app/lib/features/browse/search_screen.dart:90 builds SfSearchBar with no max length (app/lib/core/components/sf_search_bar.dart has no maxLength option). docs/api/browse-v1.md says q is trimmed, max 100 chars.
> - **Root Cause:** Client does not enforce the documented limit and does not handle the API reply for a longer q specially.
> - **Impact:** A pasted long query probably returns a validation error, shown as a generic 'Something went wrong' with a Try again button that cannot succeed until the text is shortened.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add a 100 character limit to SfSearchBar (maxLength, counter hidden) and use it in SearchScreen; add a widget test for a 101 character paste.
