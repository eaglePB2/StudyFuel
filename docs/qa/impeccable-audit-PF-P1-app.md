# Impeccable audit (native Android / Flutter): PF-P1 merchant Orders, scanner and role-aware profile

First pass of PF-P1. Format follows `impeccable-audit-SF-P6-app.md`. Operate mode, Material 3 structure, Android rubric (`audit.native.md`, `android.md`). Design brief: `docs/design/pf-p1-orders-shape.md`.

Evidence: full source of `merchant_orders_screen.dart`, `scanner/merchant_scan_screen.dart`, `core/components/sf_partner_order_card.dart` (all read in this pass); `typed_code_sheet`, `handover_result_sheet`, `sf_result_sheet`, role-aware profile through the QA report (`docs/qa/QA-PF-P1-APP/`) and its test run: `flutter analyze` clean, `flutter test` 1167 passed, including card and sheet at 200% text scale in dark mode. `PRODUCT.md` applied (android, 48dp targets, WCAG 2.2 AA, brand green as fill only, glanceable at arm's length). No `DESIGN.md`.

**Unverified:** code-based audit. No emulator, TalkBack, screenshots, landscape, tablet, Dynamic Color or real camera pass; the camera view is faked in every test.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Card info is one merged labelled node with the action as its own 48-56dp node; code is spoken character by character; alert pill is a live region. Gaps: the new-order banner's announcement and the sound toggle's state are untested with TalkBack; scanner viewfinder has no spoken guidance beyond the pill |
| 2 | Performance | 4 | Paged, lazy list; one 15 s poll tied to tab visibility and app lifecycle; no per-frame work; camera is torn down while a result is shown |
| 3 | Appearance & Theming | 3 | Order status colours and `context.sf` tokens drive cards and buttons; dark at 200% is tested. Literals: viewfinder 240dp and fixed black/white over the camera (reasonable over video, still raw values) |
| 4 | Platform Conformance | 4 | Material `AppBar`, `SegmentedButton`, `Badge`, `SnackBar`, modal bottom sheets, system Back honoured; permission rationale and "Open settings" path are the Android pattern |
| 5 | Adaptivity | 2 | Wide screens get one centred column (the brief asked for two); no landscape or tablet check; scanner layout is a column with a fixed bottom action and has not been seen in landscape |
| | **Total** | **16/20** | **Good** (14-17), with the device-verification caveat |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** The Orders tab is a segmented queue with one large action per card, a persistent Scan button in the app bar and a snackbar for transient feedback. The scanner is a pushed full-screen page with a Back button, a permission rationale, a denial path and a typed-code fallback that is always on screen. No iOS patterns, no web-shaped controls, one icon set. No violations found.

## Executive Summary
- Audit Health Score: **16/20 (Good)**
- Issues: **0 P0, 0 P1, 2 P2, 5 P3**
- Top items:
  1. [P2] The "Offline, retrying" banner never appears, because failed polls are swallowed in `paged_notifier.dart:107`. A cook whose Wi-Fi drops sees a frozen queue and gets no alerts, with no hint why (QA PF-P1-ORDR-101).
  2. [P2] The camera keeps scanning while the typed-code sheet is open (`merchant_scan_screen.dart:520-523`, QA ORDR-103): a QR read behind the sheet can submit a second handover.
  3. [P3] The brief's torch toggle and two-column wide layout were not built.
- Next steps: one emulator pass (TalkBack through Orders, the banner and the scanner; 1.3x font; landscape; a tablet), then the P2 fixes.

## Detailed Findings by Severity

**P0, P1:** None.

**P2**
- **[P2] Offline state is invisible** (`merchant_orders_screen.dart:278-290` waits on `shown.error`, which a swallowed poll never sets). Location: Orders tab. Category: Accessibility / UX. Impact: the stall trusts a stale queue and a silent alert system at the busiest moment. Guideline: system status visibility. Recommendation: surface poll failure into the state the screen already reads. `/impeccable harden`
- **[P2] Camera stays live behind the typed-code sheet** (`merchant_scan_screen.dart:520-523`: `_stopped` is set only inside `_submit`). Category: Conformance / UX. Impact: an accidental QR in frame submits while the cook types; a typed code can be lost. Recommendation: stop scanning for the sheet's lifetime and restore it on dismiss. `/impeccable harden`

**P3**
- **[P3] No torch toggle** (brief section 4): dim stalls and screens at an angle are exactly where the scanner struggles. `/impeccable adapt`
- **[P3] Wide layout is a single centred column** (brief section 3 asked for two columns at 600dp and up): a counter tablet shows one card at a time. `/impeccable adapt`
- **[P3] Literal sizes and colours** (`merchant_scan_screen.dart:606-609, 646-650, 669-682` black/white and 240dp; `merchant_orders_screen.dart:311` badge offset). Use tokens where a token exists, keep raw white and black only over the camera. `/impeccable polish`
- **[P3] Vibration is weak** (QA ORDR-102): `HapticFeedback.vibrate` follows the phone's touch-feedback setting, so the alert can be silent and still when the phone is in a pocket. `/impeccable harden`
- **[P3] Age text is only as fresh as the last poll** (`merchant_orders_screen.dart:393`): "12 minutes ago" can lag by up to one poll. Acceptable at 15 s; note only. `/impeccable polish`

Checked and not findings: the card's primary action is 56dp and takes the colour of the status it leads to, with a text label, so colour is never the only cue; the order code uses tabular numerals and is spoken per character; items wrap, never ellipsise; `highlight` honours `disableAnimations`; the scanner's primary fallback "Type code instead" is always visible and 56dp; the bad-code pill is debounced to 3 s and announced as a live region.

## Patterns & Systemic Issues
- **Failure states that are swallowed on polls** (this phase, and `paged_notifier`'s shortcut from SF-P5): fine for a student glancing occasionally, wrong for a stall that depends on alerts.
- **Device verification still lags code verification** (SF-P1 to PF-P1): TalkBack, landscape, tablet and a real camera were not run for any phase.
- **Adaptive layouts specified but not built**: the brief's two-column and torch items slipped; carry them to PF-P2 rather than forget them.

## Positive Findings
- One card, one action: the cook reads code, customer and quantities first, then taps a full-width status-coloured button; no confirmation dialogs on forward-only steps.
- The handover path is one function shared by scan, typed code and the integration test; "Hand over" on a ready card opens the scanner, so the QR proof is not bypassed.
- Result sheets cover success, already handed over, no such order and errors, each with a plain-language message.
- Permission handling never traps the cook: rationale, retry, "Open settings" and typed code are all reachable.
- Polling stops when the tab is hidden or the app is backgrounded, and the alert baseline ignores the first load.
- Original, generated alert sound with its script and licence note committed.
- The SF-P6 profile screens are reused role-aware instead of copied.

## Recommended Actions
1. **[P2] `/impeccable harden`**: show the offline banner on failed polls; stop the camera while the typed-code sheet is open; stronger vibration.
2. **[P3] `/impeccable adapt`**: torch toggle; two-column cards at 600dp and up; check landscape.
3. One emulator pass (TalkBack, 1.3x font, landscape, tablet, a real camera), then re-run `/impeccable audit`. End with `/impeccable polish` (tokens for literal sizes).
