# AF-P2 impeccable audit: AdminFuel Catalogue

Date 2026-12-07. Scope: Shops, Foods, Tags, Reviews, FAQ, FAQ categories; the food Hide and View modals, the tag Merge modal; desktop 1280 plus the 390x844 Foods list; light and dark via the strict axe scans. Evidence: `e2e/admin/screens/{shops,foods,tags,reviews,faq-*,food-*,tag-merge}*.png` from the P2 Playwright run, strict axe in light and dark on 20 states (clean; only Filament's Filter-button rule is disabled, as in AF-P1), `impeccable detect` on `backend/app/Filament` and `backend/app/Providers/Filament` (0 findings), and the source. Operate surface: Filament defaults plus the AF-P1 brand tokens. Read-only: nothing was changed.

## Audit Health Score

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Strict axe clean in both themes on all Catalogue screens; placeholder contrast fixed panel-wide (CORE-001). Open: the photo column is a blank image with the food name as alt text, so sighted users see an empty column |
| 2 | Performance | 3 | Assets local; tables load eagerly with counts as subselects; CSV export loads rows in memory (campus scale) |
| 3 | Theming | 3 | One token set carries over from AF-P1; the placeholder fix is a small inline `<style>` in a render hook rather than a token |
| 4 | Responsive | 2 | Row actions (Hide, View) fall off the right edge at 1280px on Foods, Shops and Reviews; at 390px only Photo, Name and Shop are visible |
| 5 | Implementation integrity | 4 | Detector clean; one shared moderation action, one visual pattern across shop, food and review |
| **Total** | | **15/20** | **Good** |

## Implementation Integrity verdict
Pass. Hide, restore and unhide look and read the same on all three resources, because they share `ModerationActions`. Status badges reuse the AF-P1 colour rules. No decoration, no CDN, no new colours, detector found nothing.

## Findings

No P0 or P1 findings.

- **[P2] The primary row actions are clipped at 1280px.** Location: Foods, Shops and Reviews tables (`foods-list.png`, `shops-list.png`, `reviews-list.png`). On Foods and Shops the Hide label is cut off at the card edge; on Reviews no action is visible at all without scrolling the table sideways. Hide is the main thing an admin comes here to do. Same pattern as AF-P1's Partners table. Fix: put the row actions in an actions group (one "Actions" icon button), and make secondary columns (Open now, Paused, Stock, Rating) toggleable and hidden by default. Suggested command: `/impeccable layout`.
- **[P2] The Foods list is not usable on a phone.** Location: `foods-list-mobile-390x844.png`. Only Photo, Name and Shop show; price, status and actions need horizontal scrolling. Admins use a desktop, so this is not blocking. Fix: with the column change above, show name, status and the actions group first. Suggested command: `/impeccable adapt`.
- **[P2] Empty Photo column.** Location: `FoodResource.php:74-78`. Foods without a photo get a blank image (added to give the cell button an accessible name), so the column looks broken. Fix: a visible neutral tile with the food's initial, same size as a real photo. Suggested command: `/impeccable polish`.
- **[P2] The Hide dialog's confirm button says "Submit".** Location: `food-hide-modal.png`, `ModerationActions.php`. A red button with a generic label does not say what it will do, and it reads like a delete. Fix: label it "Hide food", "Hide shop" or "Hide review" (and "Restore" on restore). Suggested command: `/impeccable clarify`.
- **[P3] Reviewer column shows an abbreviated name ("Reviewer1 M.").** Correct by spec (never the email). The full comment is only in View; consider a tooltip on the cut comment. Suggested command: `/impeccable clarify`.

## Positive
- One moderation pattern: reason first, the consequence stated in the dialog text ("Students stop seeing it. The partner still sees it, marked as hidden by an admin, with your reason."), then the optional email checkbox, default off.
- Required reason is marked and has a visible focus ring; the destructive colour is used only on Hide.
- Status is always text in a badge, never colour alone; empty cells say real words ("No ratings").
- Tags, FAQ categories and the Merge modal are axe clean in both themes with no exceptions.

## Recommended actions
1. **[P2] `/impeccable layout`**: actions group and a smaller default column set on Foods, Shops and Reviews (wishlist item; the action must be visible without scrolling).
2. **[P2] `/impeccable clarify`**: specific confirm labels in the moderation dialogs.
3. **[P2] `/impeccable adapt`**: Foods list on narrow screens.
4. **[P2] `/impeccable polish`**: visible placeholder tile for foods without a photo; last.

No P1s. P2 findings are reported only.
