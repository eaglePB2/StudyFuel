# Impeccable audit (native Android / Flutter): Studyfuel app shells + Widgetbook

Evidence: 24 emulator captures in `docs/qa/screenshots/audit/` (phone 1080x2424 and tablet 800dp; light and dark; font scale 1.0 and 1.3; picker, Student shell, Merchant shell), earlier captures `docs/qa/screenshots/01-07`, Widgetbook e2e screenshots in `app/widgetbook/e2e/screenshots/`, plus source (theme, tokens, shell) and the QA report. Debug build; not profiled. I viewed 8 of the 24 captures directly (picker dark 1.3, Student phone light 1.3, Student tablet light, Merchant tablet dark 1.3, and the earlier phone captures). The others were not individually reviewed. The lime hairline around captures is Android StrictMode's debug flash, not the app.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Order code truncates at 1.3x text scale ("#DEMO-1…"); TalkBack not run |
| 2 | Performance | 3 | Nothing heavy in the code; debug build only, not profiled |
| 3 | Appearance & Theming | 4 | Tokens throughout, dark is first-class, no raw hex outside tokens |
| 4 | Platform Conformance | 3 | Predictive Back opt-in not verified; dev tile sits in screen content |
| 5 | Adaptivity | 3 | At 800dp the merchant two-pane (>=840dp) never shows; no landscape evidence |
| **Total** | | **16/20** | **Good: address the weak dimensions** |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** NavigationBar (4 destinations) on phone, NavigationRail on the 800dp tablet, system Back handled by PopScope without trapping the user, edge-to-edge with insets respected (status bar, gesture bar), Material icons only, no Cupertino or web-shaped controls. Nothing iOS-flavoured. The two soft spots are unverified predictive-Back opt-in and a dev tile that sits in screen content.

## Executive Summary
- Audit Health Score: **16/20 (Good)**
- Issues: **0 P0, 1 P1, 5 P2, 3 P3**
- This is a foundation: the shells are deliberately empty, so most findings are about components and not-yet-exercised paths.
- Top issues:
  1. [P1] `SfOrderCard` truncates the order code at 1.3x text scale, the one string a merchant and a student both match against.
  2. [P2] Android predictive-Back opt-in not verified.
  3. [P2] Tablet width is classified by raw dp, so an 800dp tablet gets the rail but never the two-pane.
  4. [P2] Launcher icon and Android 12 splash not verified on device beyond a mid-fade frame.
- Next steps: fix the order-card wrap, then verify Back/TalkBack on the emulator, then revisit when real screens land.

## Detailed Findings by Severity

### P1
**[P1] Order code truncated at large text scale**
- Location: `SfOrderCard` (`app/lib/core/components/sf_order_card.dart`); evidence `app/widgetbook/e2e/screenshots/order-card-dark-scale-1.3.png`
- Category: Accessibility / Adaptivity
- Impact: at 1.3x on a 360dp phone the code shows as "#DEMO-1…". Order status is the core of the product (PRODUCT.md principle 2) and the code is how a student and a merchant agree on which order they mean.
- Guideline: Material text scaling: layouts must reflow, not clip, at large sizes; never ellipsize the primary identifier.
- Recommendation: let the status badge wrap below the code when width is tight (Wrap or a LayoutBuilder), or give the code priority via Flexible and move the badge. Add a text-scale 1.3 and 2.0 test that asserts the full code is present.
- Suggested command: /impeccable adapt

### P2
**[P2] Predictive Back opt-in not verified**
- Location: `app/android/app/src/main/AndroidManifest.xml`; `PopScope` in the shells
- Category: Conformance
- Impact: on Android 13+/14+ the predictive back animation needs `android:enableOnBackInvokedCallback="true"`; without it, system Back works but the preview gesture doesn't.
- Guideline: Material/Android: honour predictive Back.
- Recommendation: check the manifest flag and test the gesture on the emulator.
- Suggested command: /impeccable harden

**[P2] Two-pane never shows on an 800dp tablet**
- Location: `SfAppShell` breakpoints (rail at 600dp, two-pane at 840dp); evidence `tablet-dark-1.3-Merchant.png`
- Category: Adaptivity
- Impact: the target merchant device (a counter tablet) can be 800dp wide in portrait, so it gets a rail plus a single column and the queue/detail split in the brief is unreachable. Material window size classes put 600 to 839 in "medium" and 840+ in "expanded", so this follows the guideline, but the brief's tablet case then needs landscape.
- Recommendation: confirm the intended counter device and orientation; consider two-pane from medium for merchant orders. Capture landscape.
- Suggested command: /impeccable adapt

**[P2] Launcher icon and Android 12 splash only partly verified**
- Location: `docs/qa/screenshots/05-splash-android12.png`; no launcher capture
- Category: Conformance
- Impact: the clipping was fixed by shrinking the mark and was seen only in one mid-fade frame; the launcher icon (adaptive + monochrome) was not captured.
- Recommendation: capture the launcher with the themed-icon setting on and off.
- Suggested command: /impeccable audit (re-run)

**[P2] TalkBack not run**
- Category: Accessibility
- Impact: semantics are asserted in widget tests (labels, 48dp), including the new text-field label fix, but reading order and focus on the real shells weren't exercised on a device.
- Recommendation: one TalkBack pass over picker, Student shell, Merchant shell.
- Suggested command: /impeccable audit (re-run)

**[P2] No landscape or multi-window evidence**
- Category: Adaptivity
- Impact: portrait only was captured; landscape and split-screen on the tablet are unknown.
- Suggested command: /impeccable adapt

### P3
**[P3] Dev role switch sits in screen content**
- Location: `DevSwitchRoleTile` on Merchant Orders (`tablet-dark-1.3-Merchant.png`)
- Impact: it floats under the placeholder message and reads like a real list row. Debug-only and gated, but easy to mistake in a demo.
- Recommendation: move it into the app bar overflow or a clearly marked debug strip.
- Suggested command: /impeccable polish

**[P3] No brand mark in the app UI**
- Location: dev picker (`phone-dark-1.3-picker.png`)
- Impact: the SF mark appears on the launcher and splash only; the picker says "Studyfuel" in plain type. Cosmetic until real screens exist.
- Suggested command: /impeccable polish

**[P3] Widgetbook footer advertises an external service**
- Location: sidebar footer link in `order-card-dark-scale-1.3.png`
- Impact: shows "Golden test with Widgetbook Cloud", an upsell link in an internal tool.
- Suggested command: /impeccable polish

## Patterns & Systemic Issues
- Large-text reflow is tested for most components but not enforced as a rule for primary identifiers; the order card shows the gap.
- Device verification lags code verification: widget tests cover semantics, targets and contrast; device checks (Back, TalkBack, landscape, launcher) were done only for the happy path.

## Positive Findings
- Status colour system is consistent: the Ready badge is a green fill with dark text plus an icon and a label, so colour is never the only signal (see the e2e order-card screenshots).
- Dark theme is first-class: lighter blue primary and the same status set; the picker and shells hold contrast in dark at 1.3x.
- Tokens are the only place raw colour lives; type is the Material 3 scale in Inter with tabular figures for prices and codes.
- Contrast is checked by a unit test across every text pair in light and dark.
- Nav conforms: bar on phone, rail on tablet, 48dp targets, Back not hijacked.

## Recommended Actions
1. **[P1] `/impeccable adapt`**: reflow `SfOrderCard` at 1.3x and 2.0x so the order code never truncates; add a regression test.
2. **[P2] `/impeccable harden`**: verify predictive-Back opt-in and test the gesture on the emulator.
3. **[P2] `/impeccable adapt`**: decide the merchant counter-tablet breakpoint and orientation; capture landscape.
4. **[P2] `/impeccable audit`**: re-run after a TalkBack pass and launcher-icon capture.
5. **[P3] `/impeccable polish`**: move the dev switch into the app bar, add the SF mark to the picker, drop the Widgetbook cloud footer.
