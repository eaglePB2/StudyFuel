# AF-P2 Catalogue: implementation notes

How the backend and panel half of the Catalogue slice is built. The behaviour itself is in `af-p2-catalogue.md`; the API in `docs/api/faq-v1.md` and the three partner contract docs. The Flutter changes are not covered here.

## Run it
```
docker compose exec app php artisan migrate        # adds the moderation columns and the FAQ tables (seeded)
```
The FAQ is seeded by the migration (`2026_12_07_100100_create_faq_tables.php`) from the text the app used to ship, grouped About / Ordering & pickup / Payment / Account. It only seeds an empty FAQ, so re-running it or an admin's edits are never overwritten.

Tests: `docker compose exec app php -d memory_limit=1G vendor/bin/pest tests/Feature/Catalogue` (the whole suite takes about 12 minutes).

## Demo hook for the app's integration test
```
php artisan studyfuel:demo-admin-hide             # hides the first active food of "Kopi Corner (demo)" as an admin would
php artisan studyfuel:demo-admin-hide --restore   # puts it back
```
- Needs the demo shops (`php artisan db:seed`). Idempotent: running it twice leaves the same one food hidden, with the reason "Demo: photo breaks the house rules".
- Registered only in `local` and `testing` (`AppServiceProvider::devCommandsEnabled`, like `orders:dev-advance`), so it does not exist in production. It writes no audit entry (no admin is signed in).
- After it, `GET /partner/foods` for `merchant@studyfuel.test` returns that food with `admin_hidden: {at, reason}` and `counts.off` includes it.

## How it fits together
- **One visibility rule**: `Food::scopeVisibleToStudents()` (on the menu, not removed, shop listed) replaces every ad-hoc filter: browse list, detail, search, tag filter, popular tags, reviews of a food, `CheckoutQuoter`, and the partner tag suggestions' `food_count`. Its first half is `Food::scopeOnMenu()` (`is_active` and not admin-hidden), also used for a shop's derived tags and the Shops table's "visible foods". A hidden food in a cart gets the existing `unavailable` line problem, so checkout answers `cart_invalid` as before. `is_active` stays the partner's own switch, `admin_hidden_at` is separate, and switching `is_active` on never unhides.
  - Behaviour change: the quote of an unlisted shop now marks its foods `unavailable` (before: only `blocking: merchant_unavailable`). `can_order` is false either way.
- **Ratings cache**: `Food::refreshRating()` recomputes `rating_average` and `rating_count` from the visible ratings, without touching `updated_at`. The student rating write and an admin hide or unhide call it in the same transaction, after locking the food row (same lock order in both, food first).
- **One moderation service**: `App\Services\Admin\Moderation` (`hide`, `restore`, `isHidden`) serves shops, foods and reviews. It validates the reason (5 to 300), locks the row, writes the state and the audit entry in one transaction, refreshes the rating cache for reviews, and queues the mail. The panel side is one pair of actions, `App\Filament\Support\ModerationActions` (`hide`, `restore`; the labels "List again" and "Unhide" are parameters), used by the three tables. Rule refusals throw `AccountRuleException` and `AccountActions::guard` turns them into a red notification, as in AF-P1.
  - State: shop = `is_active` false plus `unlisted_reason`; food = `admin_hidden_at` and `admin_hidden_reason`; review = `hidden_at` and `hidden_reason`.
  - Audit actions: `shop.hidden`, `shop.listed`, `food.hidden`, `food.restored`, `review.hidden`, `review.unhidden`, each with `changes = {hidden: [old, new], reason: [old, new]}`. Tags: `tag.renamed`, `tag.merged` (`{merged: [source, target], links_moved: [null, n]}`, subject = the target), `tag.deleted` (`{name, foods}`). FAQ: `faq.created|updated|deleted|moved`. `export.shops` as in AF-P1.
  - "List again" is refused with "Reactivate the partner first." while the partner is deactivated. Deactivating a partner (AF-P1) now sets `unlisted_reason` to "Partner account deactivated" (`Accounts::DEACTIVATED_REASON`); reactivating leaves the shop hidden until "List again". The Shops status is derived: Listed, Partner deactivated (shop unlisted and partner deactivated), else Hidden by admin.
  - Hiding a shop that is already unlisted is refused (it would overwrite the deactivation reason); the Hide button is hidden there.
- **Mail**: `App\Notifications\CatalogueModerated` (queued, after commit). It names what was hidden or restored, the reason (hide only) and "Contact the StudyFuel team if you think this is a mistake". It never carries the admin. It is sent only when "Also email the partner" is ticked and the partner account is Active (not Invited, not Deactivated).
- **Tags** (`App\Services\Admin\Tags`): rename uses the partner tag rules (`Tag::isValidName`, shared with the partner food request) and regenerates the slug; merge moves the links the target does not already have, deletes the source (leftover duplicate links cascade away) and returns the count; delete shows the usage count. The usage count includes removed foods. The row actions use the `manage` ability, so no tag can be created or edited through a form.
- **FAQ** (`App\Services\Admin\Faq`, `App\Filament\Support\FaqActions`): categories and entries share one service and one set of row actions. New items go to the end; an entry moved to another category goes to the end of it. Reorder is **Move up / Move down** buttons that swap with the neighbour and renumber 1..n (accessible and testable; no drag and drop). A category with entries cannot be deleted. The preview of the published list was skipped (spec: only if cheap); use `GET /v1/faq`.
- **Screens** are Filament resources with a single list page each (`Shops`, `Foods`, `Tags`, `Reviews`, `FaqCategories`, `FaqEntries`), under the **Catalogue** group. Shop, food and review "View" is a modal from the resource infolist, so there are no view pages. Policies: `CataloguePolicy` (shops, foods, reviews and tags: look and `manage`, never create/edit/delete) and `FaqPolicy` (full), registered in `AppServiceProvider`. The nav entry "FAQ" is the entries resource; "FAQ categories" is the other.
- **Foods table** lists removed foods too (`withTrashed`), as "Removed", with no actions. **Shops CSV** reuses `AccountActions::exportCsv`. Empty cells use words ("No ratings", "Not set", "No"), no placeholder dash (AF-P1 CORE-013); status badges use the existing success/gray colours.
- **Placeholder contrast (CORE-001)**: Filament's `.fi-ta-placeholder` / `.fi-in-placeholder` (gray-400 light, gray-500 dark, under 3:1) are recoloured once by a `HEAD_END` render hook in `AdminPanelProvider::boot`: gray-600 on light, gray-400 on dark (both over 5:1).
- **Partner API**: `admin_hidden` on PartnerFood and on the store, `hidden` on PartnerReview. `GET /partner/reviews` now includes hidden reviews; `PartnerSales::reviews(withHidden: false)` keeps them out of `recent_reviews`, and the rating stats never saw them.
- **FAQ API**: `FaqController`, route `GET /api/v1/faq`, `throttle:60,1`, `Cache-Control: public, max-age=300`.
- **Folded in**: AF-P1-AUDT-003 (the audit table eager-loads `admin` and `subject`, and a shop subject's `user`); AF-P1-STUD-006 (`Csv::cell` leaves `^\+?[0-9][0-9 ()-]*$` alone).

## Deferred
- Tags have no `created_at` column, so the Tags table has no "created" column (the spec lists one). Adding it needs a migration and a backfill choice; left for the manager to decide.
- No FAQ preview, no drag and drop reorder.
- The FAQ migration seed has no `down` for the data (dropping the tables removes it).
- Playwright flows and axe on the new screens: after QA, via `e2e-tester`.
- axe: Foods photo column now sets img alt to the food name (names Filament's click-to-view button); the table Filter button's label-content-name-mismatch is disabled in the spec only, as in AF-P1.
