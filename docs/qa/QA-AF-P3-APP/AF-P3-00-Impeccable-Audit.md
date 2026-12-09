# AF-P3 App: impeccable audit (native, Android)

Scope: `git diff aa2fe73..aeaa2f7 -- app/lib`. Student Orders list (History, Refunded badge and date label), student order details (refund notice banner; no QR, rate or Progress for a refunded order), partner History card, `SfStatusBadge` refunded variant. Source-level audit (no DESIGN.md in repo; PRODUCT.md a11y targets: WCAG 2.2 AA, 48dp, brand green never as text on light). Not run on a device; contrast values computed from `sf_palette.dart` / `sf_theme.dart`.

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Badge = icon + text + spoken label; refunded and collected share one fill (told apart by icon and label only); banner is a live region and also fires on first load |
| 2 | Performance | 4 | Reuses existing paged list; one `where` over a page; nothing heavy |
| 3 | Appearance & Theming | 3 | No hard-coded colours; refunded has no token of its own (`shortcut:` in `order_status.dart:34`) |
| 4 | Platform Conformance | 3 | Standard Material card, badge and banner; a refunded order still opens a details screen as expected |
| 5 | Adaptivity | 3 | Details body capped at maxContentWidth; time label on cards is single-line and ellipsizes at large text scale |
| **Total** | | **16/20** | Good |

P0: 0. **P1: 0.** P2: 2. P3: 2.

## Platform Conformance Verdict

Pass. Material 3 components and the existing Sf* widgets only; no iOS-shaped controls, no new navigation, no gesture changes. The refunded details screen drops the QR panel, rating row and Progress timeline, so nothing actionable is left behind a closed order.

## Verified from source

- Contrast, refunded badge (`collected` pair): `onGrey #0A0A0A` on `brandGrey #808080` = about 5.0:1 text (AA). Badge fill vs card surface: vs light card white about 3.9:1, vs dark surface `#121316` about 4.7:1 (both clear the 3:1 non-text bar). Same pair in light and dark (`sf_colors.dart:69,84`).
- Contrast, info banner: light `#101B2E` on `#DDE3F5` about 12:1; dark `#DDE3F5` on `#3E4759` about 7:1 (`sf_theme.dart:20-21,50-51`). Brand green is not used as text anywhere in the diff.
- Semantics: `SfStatusBadge` has `Semantics(label: 'Order status: Refunded', excludeSemantics: true)` and the icon is decorative, so state is never colour-only. `SfInlineBanner` is `liveRegion + container`, icon wrapped in `ExcludeSemantics`.
- Text scaling: all new text uses theme text styles (sp scaled). Banner body wraps (no `maxLines`); the details `ListView` scrolls. `SfOrderCard` time label is `maxLines: 1` with ellipsis (see P3).
- Touch targets: no new tappable element; the card `InkWell` is full width and well above 48dp.
- Dark theme: refunded reuses the existing dark `collected` and `secondaryContainer` roles; no new colours to break.
- Behaviour: details polling stops once `isActive` is false, so a refunded order stops polling; the active to refunded transition is still caught while polling.

## Findings

- [P2] Partner history label shows only a clock time for a refund: `merchant_orders_screen.dart:223` uses `clockLabel`, but a refund is done by an admin later, often on another day, so "Refunded 3:20 PM" is ambiguous. The student side uses `dateLabel` (`orders_screen.dart:132`). Category: Accessibility/clarity. Command: clarify.
- [P2] Refunded and Collected are the same grey fill (`order_status.dart:34`, flagged `shortcut:` by the author). In the mixed History list they differ only by icon (`undo` vs `shopping_bag`) and a 8-letter label; for glance reading (PRODUCT.md principle 4) a distinct token would help. Not a WCAG failure because the state is not colour-only. Command: colorize.
- [P3] `SfOrderCard` time label is one line with ellipsis (`sf_order_card.dart`, label row). At 200% font scale "Refunded Dec 9, 2026" can be truncated next to the price. Verify at `font_scale 1.3` and 2.0. Command: adapt.
- [P3] The refund banner is a live region, so TalkBack announces it unprompted every time a refunded order is opened (`order_details_body.dart:101-108`). It is a static fact on load; consider a non-live notice. Command: polish.

## Patterns & Systemic Issues

None new. The only theming debt is the shared-colour shortcut, already documented in code.

## Positive Findings

- State carried by icon, text and spoken label, never colour alone.
- Refunded order removes every control that no longer applies (QR, rate, Progress) rather than disabling them.
- Reason text is optional and the banner handles an empty reason cleanly.
- Active partner queue defensively filters refunded orders; `dateLabel` extracted and reused instead of duplicated.
- Zero hard-coded colours in the diff.

## Recommended Actions

1. **[P2] `/impeccable clarify`**: add the date to the partner History "Refunded" label (`merchant_orders_screen.dart:223`).
2. **[P2] `/impeccable colorize`**: decide whether Refunded needs its own status token distinct from Collected, keeping AA text contrast and a 3:1 fill in both themes.
3. **[P3] `/impeccable adapt`**: check order card labels at 130% and 200% font scale.
4. **[P3] `/impeccable polish`**: make the refund banner non-live on first load.

Re-run `/impeccable audit` after fixes to see the score improve.
