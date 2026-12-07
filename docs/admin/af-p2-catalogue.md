# AdminFuel P2 Catalogue: spec v1

This is the spec for phase AF-P2 Catalogue. It adds Filament screens to the `/admin` panel from AF-P1, a small public FAQ API, and two app changes:
- the student FAQ screen;
- "hidden by admin" notices in the partner tabs.

Phase and module tables are in `CLAUDE.md` (AdminFuel). The panel rules are in `docs/admin/af-p1-accounts.md`: access, policies, audit log, CSV and look all carry over unchanged. API conventions are in `docs/api/auth-v1.md`.

## Decisions (agreed 2026-12-07)
- **One moderation pattern.** Hiding a shop, a food or a review works the same way everywhere:
  - The admin must give a **reason** (5–300 characters).
  - The admin can tick **"Also email the partner"**. It is off by default; the mail is queued.
  - The action is recorded in the audit log.
  - Students stop seeing the item.
  - The partner keeps seeing it, with a **"Hidden by admin"** badge and the reason.
  - **Restore** clears the hidden state. It takes no reason and has the same email option.
- **Tag merge** moves every food link from the source tag to the target tag, skipping duplicates, then deletes the source tag. It runs in one transaction and writes one audit entry with the number of links moved.
- **FAQ** has categories, each holding an ordered list of entries. Admins can reorder both and publish or unpublish each entry. The app's built-in FAQ text is removed.
- Two AF-P1 wishlist items are folded in, because this phase works in the same tables and exports:
  - AF-P1-AUDT-003: the audit table's N+1 query.
  - AF-P1-STUD-006: the `+` rule in CSV export.

## Data model
| Table | Change |
|---|---|
| `merchants` | Add `unlisted_reason` (string 300, nullable). `is_active` keeps its meaning (listed or not). A shop is **hidden by an admin** when `is_active = false` and `unlisted_reason` is not null. AF-P1 partner deactivation sets the reason to "Partner account deactivated". |
| `foods` | Add `admin_hidden_at` (timestamp, nullable) and `admin_hidden_reason` (string 300, nullable). This is separate from `is_active`, which stays the partner's own on/off switch. |
| `food_ratings` | Add `hidden_reason` (string 300, nullable). `hidden_at` already exists and is already respected by every read. |
| `faq_categories` | New: `id`, `name` (string 60, unique), `position` (int), timestamps. |
| `faq_entries` | New: `id`, `faq_category_id` (FK, restrictOnDelete), `question` (string 200), `answer` (text, plain, up to 2000 characters), `position` (int), `is_published` (bool, default true), timestamps. |

**One visibility rule.**
- Add `Food::scopeVisibleToStudents()`. A food is visible when:
  - `is_active`;
  - `admin_hidden_at IS NULL`;
  - not soft-deleted;
  - its merchant `is_active`.
- Every student read uses this scope instead of its own `where` chain:
  - browse lists, food detail, search, tag pages;
  - merchant detail food list;
  - `CheckoutQuoter`.
- A hidden food in a cart gets the same blocking checkout error as an unavailable food. There is no new error code.

**Ratings cache.** `foods.rating_average` and `rating_count` are cached. Move the recompute in `RatingController` (line ~47) into one method, e.g. `Food::refreshRating()`. Rating create and update, admin hide and admin unhide all call that method, in the same transaction.

**Seed.** A migration or seeder loads the current `app/lib/features/profile/faq_data.dart` entries into `faq_categories` and `faq_entries`, grouped into a few sensible categories (e.g. "About", "Ordering & pickup", "Payment", "Account"). This is the project's own copy, not legacy material. It is idempotent.

## Panel screens
Navigation group **Catalogue**: Shops, Foods, Tags, Reviews, FAQ. All admins can use every screen. Super admin is not required.

### Shops
- **Table**:
  - shop name and partner, with a link to the AF-P1 partner;
  - status: Listed, Hidden by admin, or Partner deactivated;
  - open now, and paused (with "until" if set);
  - number of visible foods, average rating.
  - Search by shop and partner name. Filter by status and paused.
- **View** (read-only): profile fields, photo, opening hours and break per weekday in `config('studyfuel.timezone')`, and the pause state.
- **Actions**:
  - **Hide**, using the moderation pattern.
  - **List again**: sets `is_active = true` and clears `unlisted_reason`. It is refused while the partner account is deactivated, with the message "Reactivate the partner first". This is where a reactivated partner's shop comes back (AF-P1 left it hidden).
- **CSV export**: the current filtered rows.

### Foods
- **Table**:
  - photo thumbnail, name, shop, price (RM from sen);
  - stock;
  - status: Visible, Off (partner), Hidden by admin, or Removed (soft-deleted);
  - rating.
  - Search by name and shop. Filter by shop and status.
- **View**: the fields above, tags, description, and the 5 newest reviews.
- **Actions**: Hide and Restore, using the moderation pattern. A soft-deleted food can't be hidden or restored; it is the partner's to delete.
- No create, edit or delete. The menu belongs to the partner (PF-P2).

### Tags
- **Table**: name, slug, number of foods using it (counting all of them, not only visible foods), created. Search by name.
- **Actions**:
  - **Rename**: the same normalising and uniqueness rules as the partner tag input (`partner-menu-v1.md`). The slug is regenerated.
  - **Merge into…**: pick a target tag. The source can't be the same as the target. The merge follows the decision above.
  - **Delete**: confirm with the usage count shown. The links cascade.
- Every action is audited.

### Reviews
- **Table**: stars, comment (cut to 120 characters, full text in View), reviewer (`reviewerName()`, never the email), food, shop, status (Visible or Hidden), created. Filter by stars, status and shop. Search the comment text.
- **Actions**: Hide and Unhide, using the moderation pattern. Both refresh the food's rating cache.

### FAQ
- **Categories**: create, rename, reorder, delete. A category that still has entries can't be deleted; the form says to move or delete its entries first.
- **Entries**: create and edit (category, question, answer, published), reorder within a category, delete with confirmation.
- Every write is audited. Preview the published list as the app will show it, if Filament makes that cheap. Otherwise skip it.

### Moderation mail
- One queued notification, `CatalogueModerated`, with:
  - what was hidden or restored (shop name, food name, or the first 80 characters of the review with the food name);
  - the reason;
  - "Contact the StudyFuel team if you think this is a mistake".
- It never includes the admin's name or email.
- It is sent to the partner account's email, only when the box was ticked, and only when the account is active.

## API changes
Both sides build against this section. The backend session also updates the existing contract docs it touches: `partner-menu-v1.md`, `partner-store-v1.md` and `partner-dashboard-v1.md`.

### `GET /v1/faq` (public, no auth, throttled 60/min per IP)
**200**
```json
{ "data": [ { "id": 1, "name": "Ordering & pickup", "entries": [ { "id": 4, "question": "How do I order?", "answer": "…" } ] } ] }
```
- Categories are ordered by `position`, and entries by `position`.
- Only published entries are included. Categories with no published entries are left out.
- The response carries `Cache-Control: public, max-age=300`.

### Partner resources (additions, nothing removed)
- **PartnerFood** gains `"admin_hidden": null | { "at": ISO, "reason": "…" }`.
  - `GET /partner/foods` counts: an admin-hidden food counts under `off`, not `on`.
  - The partner can still edit the food and its stock. Turning `is_active` on does not make it visible while it is admin-hidden.
- **Partner store** (`GET /partner/store`) gains `"admin_hidden": null | { "reason": "…" }`. It is set when the shop is hidden by an admin and `unlisted_reason` is set.
- **PartnerReview** (`GET /partner/reviews`) now **includes** hidden reviews. Each one has `"hidden": null | { "reason": "…" }`.
  - This changes `partner-dashboard-v1.md`, which said hidden reviews are never listed.
  - Hidden reviews still never count in any stat, average or `recent_reviews`.

## App changes
- **Student FAQ screen** (`features/profile/faq_screen.dart`):
  - It fetches `GET /v1/faq` and shows section headers per category, with the existing expand/collapse rows under each.
  - It shows a loading state, and an error with Retry.
  - It caches the last good response in `shared_preferences` and shows it straight away while it refreshes, so the screen works offline after the first load.
  - Delete `faq_data.dart`.
- **Partner Menu tab**: an admin-hidden food shows a "Hidden by admin" badge on its row (not by colour alone: badge text plus icon). The edit screen shows the reason in a notice at the top. The on/off switch stays usable, with the helper text "Students won't see this until an admin restores it".
- **Partner Store tab**: when the shop is hidden by an admin, a banner at the top reads "Your stall is hidden by an admin: {reason}".
- **Partner reviews screen**: a hidden review shows a "Hidden by admin" badge and the reason, and its text is shown dimmed. Use the design system's tokens and existing `Sf*` widgets. Add a Widgetbook use case for any new widget.

## Folded-in AF-P1 wishlist
- **AF-P1-AUDT-003**: eager-load the `subject` relation (and the admin) in the audit log table.
- **AF-P1-STUD-006**: `Csv::cell` leaves a value matching `^\+?[0-9][0-9 ()-]*$` (a phone number) alone. Any other cell starting with `=`, `+`, `-`, `@`, tab or carriage return still gets the `'` prefix. Test both cases.

## Tests
- **Pest**:
  - `visibleToStudents` covers every student read path, plus a checkout with a hidden food.
  - Hide and restore for shop, food and review:
    - the reason is required;
    - the audit entry is written;
    - mail is sent only when ticked and the account is active;
    - the rating cache is refreshed for reviews.
  - "List again" is refused for a deactivated partner.
  - Tag rename, merge and delete:
    - a merge with overlapping links leaves no duplicates;
    - the source is deleted;
    - the count is in the audit entry.
  - FAQ CRUD, ordering, publishing, and the category delete guard.
  - `GET /v1/faq` shape, filtering and cache header.
  - The partner resources' `admin_hidden` and `hidden` fields, and the counts.
  - Policies: only admins can reach any Catalogue screen.
  - The CSV phone rule.
- **Flutter**:
  - Widget tests: the FAQ screen's loading, error, cached and loaded states, and each partner badge and banner.
  - Integration test on the emulator: open the FAQ from Profile; in the partner Menu, see a food an admin hid. The seed or a dev route sets up that food.
- **Playwright** (`e2e-tester`, after QA PASS):
  - hide a food with a reason and the email ticked, then see the mail in Mailpit;
  - merge two tags;
  - add an FAQ entry, then see it in `GET /v1/faq`;
  - hide a review and see the food rating change.
  - Run axe on every Catalogue screen in light and dark mode.

## Out of scope for AF-P2
- Admin editing of a partner's food or shop content.
- Food or tag creation by admins.
- Rich text or images in the FAQ.
- An FAQ for partners.
- Partner appeals inside the app.
- Orders and refunds (P3), dashboard (P4).
