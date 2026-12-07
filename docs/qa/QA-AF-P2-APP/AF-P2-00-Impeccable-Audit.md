# AF-P2 App: impeccable audit (native, Android)

Scope: FAQ screen, partner Menu row and edit form, Store banner, hidden review tile, `SfHiddenByAdminBadge`. Source-level audit (no DESIGN.md in repo; PRODUCT.md a11y targets: WCAG 2.2 AA, 48dp).

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Badge = icon + text; menu row spoken label says "on the menu" for an admin-hidden active food |
| 2 | Performance | 4 | Cache-first FAQ; nothing heavy |
| 3 | Appearance & Theming | 4 | Tokens and existing Sf* widgets only |
| 4 | Platform Conformance | 3 | Standard ExpansionTile/Switch/Banner; no pull-to-refresh on FAQ |
| 5 | Adaptivity | 3 | FAQ capped at maxContentWidth; long reasons untested at large text scale |
| **Total** | | **17/20** | Good |

P0: 0. **P1: 0.** P2: 2. P3: 2.

- [P2] Menu row semantics: `menu_food_row.dart:39-40` says "hidden by admin, on the menu" when `isActive`. Use `countsAsOn` for the on/off wording (same as QA AF-P2-FOOD-001). Command: clarify.
- [P2] Hidden-review tile dims food name and comment but not stars/byline; badge + reason carry the state, so acceptable, but check dimmed text still meets AA in dark mode. Command: polish.
- [P3] FAQ shows cached data silently when a refresh fails; no hint it may be stale. Command: harden.
- [P3] Store/Menu notices with very long reasons: verify wrapping at 200% text scale. Command: adapt.

Positives: state never colour-only; one shared badge widget reused; FAQ has loading, error+Retry, empty and cached states; null-safe parsing.
