---
issue_id: "QA-SF-P1-APP-10"
name: Order card at large text scale
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### SF-P1-CORE-005: SfOrderCard no longer truncates the order code at large text scale (impeccable audit P1 fixed), but at 2.0x the code soft-wraps mid-token and the time label ellipsizes.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX, accessibility (large text). Source: impeccable audit P1 (`docs/qa/impeccable-audit-SF-P1-app.md`). Delta commit 05691fc.
> - **Observation:** `app/lib/core/components/sf_order_card.dart:57-73` now uses a full-width `Wrap` (spaceBetween) with the code `Text` (no `maxLines`, no `overflow`) and the badge, so the badge drops below the code when tight. Screenshot `order-card-dark-scale-2.0.png` shows the full code intact but split as `#DEMO-104` / `2`, the time label as `Today, ...` (`sf_order_card.dart:93-102`, `maxLines: 1` + ellipsis) and the items summary clipped at 2 lines (`:85-86`). At 1.3x the code is intact on one line with the badge below. Normal-width layout is unchanged (single run, code left, badge right). Whole card is still one `InkWell` (48dp tap test and semantics tests pass).
> - **Root Cause:** The code `Text` soft-wraps at any character when wider than the card, and the time label is still constrained to one line.
> - **Impact:** The pickup code is never lost, which meets the audit requirement, so this is not a Bug. At 2.0x, a one-character orphan line is hard to read for a code read aloud at pickup, and the time is cut off. The new tests assert `find.text('#code')`, no exception, `overflow != ellipsis` and `maxLines == null` (`app/test/core/components/sf_order_card_test.dart:66-93`): meaningful for the regression but they check widget properties, not the rendered line count or width, so they would not catch the orphan wrap. Coverage: 2 scales x 2 codes x 5 statuses = 20 cases, 360dp default test surface.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Optional. Let `timeLabel` wrap (`maxLines: 2`) at large scale. Consider an unbreakable-code treatment (e.g. scale-down or non-breaking hyphen) so the code does not orphan a character. Optionally assert rendered height or line count in the test.

> [!check] 2026-11-28 Re-Audit
> - **Status:** Fixed (primary audit finding: code truncation). Residual 2.0x wrap and time-label ellipsis remain as this open Low wishlist.
> - **Resolution:** `sf_order_card.dart:57-73` Row/Expanded replaced by Wrap; 20 new tests at `sf_order_card_test.dart:66-93` pass.
> - **Sign-off:**
