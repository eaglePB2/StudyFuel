---
issue_id: "AF-P2-TAG-002"
name: Tags table lacks created column
type: Wishlist
status: Open
severity: Low
module: "TAG"
---
### The Tags table has no "created" column the spec lists, because the `tags` table has no timestamps.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Spec deviation (documented, ruled Wishlist, not a Bug)
> - **Observation:** docs/admin/af-p2-catalogue.md:77 asks for name, slug, usage count and created. TagResource.php:40-44 shows name, slug and Foods only. database/migrations (create_tags_table) has no created_at, so there is nothing to show. The builder disclosed the gap at af-p2-notes.md Deferred. Ruling: the requirement cannot be met from existing data, nothing wrong is shown, and moderation works without it, so it does not block.
> - **Root Cause:** The spec assumed a timestamp column the data model never had.
> - **Impact:** Admins cannot see how old a tag is when judging cleanup.
> - **Action Items:**
>   - [ ] `Backend`: Manager decides: either amend the spec to drop 'created', or add a nullable `created_at` migration with no backfill (blank for old tags, shown as 'Before AF-P2' text, not a placeholder).
>   - [ ] `Frontend`: None
