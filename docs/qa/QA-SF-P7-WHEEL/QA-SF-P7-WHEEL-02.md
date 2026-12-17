---
issue_id: "QA-SF-P7-WHEEL-02"
name: Wheel tests miss prop-change cases
type: Wishlist
status: Closed
severity: Medium
module: "SLOT"
---
### The wheel's unit tests never change `selected` or `options` after the first build, nor test a fling, partner themes or axe.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test coverage (`app/test/core/components/sf_slot_wheel_test.dart`)
> - **Observation:** The 12 tests cover render, tap, full row, drag snap with tie, all full, one slot, empty, semantics, 200% text, reduced motion and dark. Missing: `selected` changed from outside (scroll to it, no double commit), `options` replaced (bug 01), options shrinking below the centre, a fling past the end, a drag with no movement (no report), light-only reduced-motion jump assertion, and the partner themes (only dark student theme is built). No axe or TalkBack coverage: this is a Flutter app, so there is no `@axe-core/playwright` spec for these screens. I ran the first four cases in a temporary test: external `selected` 5 scrolled to 5 without error, shrinking to 3 rows settled on 2 without exception.
> - **Root Cause:** Tests were written for the first-build path only.
> - **Impact:** Medium: the refresh path (bug 01) shipped untested.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add the missing cases to `sf_slot_wheel_test.dart`; add one build under `SfTheme.partnerLight()` / `partnerDark()`; add a Widgetbook use case "Refresh" if cheap.


> [!check] 2026-12-17 Re-Audit
> - **Status:** Fixed
> - **Resolution:** `sf_slot_wheel_test.dart:181-258` adds re-seek (open becomes full, empty to non-empty, selected to null, external selection, shrinking list), fling onto a full row, a no-movement drag, and a partner-theme build. Widgetbook "Refresh" case and axe remain not applicable or optional (Flutter app).
> - **Sign-off:** 
