---
issue_id: "SF-P3-SRCH-116"
name: Cap units differ field vs notifier
type: Wishlist
status: Open
severity: Low
module: "SRCH"
---
### The field counts grapheme clusters, the notifier counts code points, and the contract only says "chars".
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract / consistency
> - **Observation:** LengthLimitingTextInputFormatter counts grapheme clusters (not UTF-16 units; its truncate uses CharacterRange), search_notifier.dart:46-49 counts runes, docs/api/browse-v1.md:57 says "max 100 chars" with no unit. Laravel max:100 counts characters (code points), so runes is the safe reading; bytes are not meant.
> - **Root Cause:** Two different units for one limit and an ambiguous contract.
> - **Impact:** Text made of combining marks or ZWJ emoji can show 100 clusters yet exceed 100 code points, so the notifier cuts it (possibly mid-cluster) and the searched q differs from the visible text. Surrogate pairs themselves are safe. Very rare.
> - **Action Items:**
>   - [ ] `Backend`: Clarify in docs/api/browse-v1.md that the limit is Unicode characters (code points).
>   - [ ] `Frontend`: Optionally use a rune-counting formatter so the field and q agree.
