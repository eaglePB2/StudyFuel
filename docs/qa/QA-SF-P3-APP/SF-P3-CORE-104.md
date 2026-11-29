---
issue_id: "SF-P3-CORE-104"
name: Pixel literals in skeletons and pill
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### Skeleton sizes and the status pill icon use raw numbers instead of tokens.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Design-token hygiene
> - **Observation:** Skeleton sizes such as 112, 104, 180, 72 in app/lib/features/browse/home_popular_foods_section.dart:25, home_partners_section.dart:91, food_details_screen.dart:67, search_tags_section.dart:28; app/lib/core/components/sf_status_pill.dart:59 (icon size 16) and sf_status_pill.dart:54 (SfSpacing.sm + 2). No colour or padding literals found.
> - **Root Cause:** No size tokens for skeleton blocks and small icons.
> - **Impact:** None visible; weakens the 'tokens only' rule.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add SfSizes entries (small icon, skeleton row height) and use them.
