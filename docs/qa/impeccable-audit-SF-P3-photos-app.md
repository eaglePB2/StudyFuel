# Impeccable audit: food and stall photos (app), native Android Flutter

Date 2026-12-13. Command: `impeccable audit` (code-level; no emulator, no goldens). Scope: screens whose look changed in commits 7e0fe5a and 22a94e4:
1. Home: popular foods (`FoodSummaryCard`) and stall cards (`_PartnerCard` in `home_partners_section.dart`).
2. Search results and the merchant details food list (both `FoodSummaryCard`).
3. Food details hero (`food_details_body.dart` `_Hero`).
Shared code: `sf_network_image.dart`, `sf_food_card.dart`, `sf_merchant_card.dart`.

PRODUCT.md read (Operate mode; students one-handed and hurried). No DESIGN.md. Nothing was fixed beyond the QA fix commits.

## Score: 18 / 20 (Excellent)

| # | Dimension | Score | Why |
|---|-----------|-------|-----|
| 1 | Accessibility | 4 | The photo is excluded from semantics, so the card still reads as one node with an unchanged label; the image is never announced twice. Fallback icon is also silent. No motion, so nothing for Reduce Motion |
| 2 | Performance | 3 | Decodes at slot size x dpr with the fit policy (no full-size thumbnails); one `Image` per card. Only the in-memory `ImageCache`, no disk cache, so photos refetch after a cold start |
| 3 | Appearance & Theming | 4 | Only `SfRadius`, `SfSpacing` and theme colours; the placeholder is the existing tonal slot, so light and dark both work. No new literals |
| 4 | Platform Conformance | 4 | Stock `Image`, `Card` and `InkWell`; touch targets and back behaviour untouched |
| 5 | Adaptivity | 3 | Slot size is fixed in every state, so text never jumps; hero fills the content width. No 2.0x text-scale test with a loaded photo, and a landscape source in the 80 dp slot decodes a little under slot size and is upscaled by cover |
| | **Total** | **18/20** | Excellent |

## Findings

- P0: none.
- P1: none.
- P2: none.
- P3 (3)
  1. The placeholder swaps to the photo with no fade (`sf_network_image.dart` `frameBuilder`). Fine for a hurried user; a short crossfade (skipped under Reduce Motion) would feel less abrupt.
  2. No persistent image cache (already SF-P3-CORE-121, Wishlist). Photos reload after a cold start on a slow campus network.
  3. The fit decode targets the larger slot side, so a non-square source in the square 80 dp slot is slightly soft. The server stores 800x800 squares, so this only affects a future non-square upload path.

## What is good (keep)

- One widget for every photo slot: null, loading and error all land on the same placeholder, and the slot size never changes, so lists do not reflow when images arrive.
- The 2:1 hero stretch (SF-P3-CORE-119) is fixed at the root: one decode rule for every slot, with a test that fails on the old exact policy.
- Cards keep their merged screen-reader label; the new image parameter does not touch semantics.
