---
issue_id: "SF-P6-FAQ-108"
name: Contact address is not actionable
type: Wishlist
status: Open
severity: Low
module: "FAQ"
---
### The FAQ tells students to email help@studyfuel.example, an address that cannot receive mail and is plain text.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Copy
> - **Observation:** faq_data.dart:55-56 (last entry). The file comment says it is fictional, which is right for the repo, but the screen presents it as real.
> - **Root Cause:** Placeholder address.
> - **Impact:** A student cannot reach support from the app.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Before release take the real address from config and make it tappable or copyable.
