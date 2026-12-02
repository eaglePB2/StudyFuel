# Impeccable audit (native Android / Flutter): SF-P6 Profile & Support screens and components

First pass of SF-P6 (no earlier SF-P6 audit). Format and scoring follow `impeccable-audit-SF-P5-app.md`. Operate mode, Material 3 structure.

Evidence: full source of `profile_screen`, `profile_header`, `avatar_sheet`, `edit_profile_screen`, `change_password_screen`, `appearance_sheet`, `faq_screen` (all `app/lib/features/profile/`), `core/components/sf_avatar.dart`, `sf_list_row.dart`, and `AuthField` behaviour. Context: `PRODUCT.md` (platform android, 48dp targets, WCAG 2.2 AA, brand green `#7ED957` as fill only). There is no `DESIGN.md`. The impeccable context launcher is not present at the project path, so PRODUCT.md rules are taken from SF-P5. Android rubric (`audit.native.md`, `android.md`) applied.

**What was run:** `flutter test test/features/profile test/core/components/sf_avatar_test.dart test/core/components/sf_list_row_test.dart` in `app/`: **72 tests passed**. `profile_render_test.dart` renders every profile screen at **200% text scale in dark mode on 360x800** and asserts no overflow.

**Unverified:** code-based audit. No emulator, TalkBack, screenshots, landscape, Dynamic Color or real photo-picker pass. Announcements and focus come from source plus widget tests.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Rows are one labelled 48dp button each (label plus current value); avatar is one labelled button; form errors focus the first bad field; error banners are live regions. Gaps: avatar not keyboard/switch focusable, upload progress unlabelled, nothing verified with TalkBack |
| 2 | Performance | 4 | Short static lists, one provider-driven header, stats load never blocks the header; avatar image decoded at full size is the only note |
| 3 | Appearance & Theming | 4 | Theme roles and `context.sf` tokens throughout; green only as a fill (initials badge); dark at 200% text is tested; destructive uses `scheme.error` |
| 4 | Platform Conformance | 4 | Material `AppBar`, `RefreshIndicator`, modal bottom sheets with drag handle, `RadioListTile`, `ExpansionTile`, `SnackBar`; standard Back |
| 5 | Adaptivity | 3 | Content capped at `maxContentWidth`, scrolls, 200% tested; no landscape test, sheets use `SafeArea` and scroll |
| | **Total** | **18/20** | **Excellent** (18-20), with the device-verification caveat |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** Profile is a tab with a settings list; Edit profile, Change password and FAQ are pushed pages; Appearance and photo actions are bottom sheets (the right Android pattern for short choices). Success is a `SnackBar`; failures are inline banners and field errors. No web-shaped controls, no iOS patterns, a single icon set (Material icons). No violations found.

## Executive Summary
- Audit Health Score: **18/20 (Excellent)**
- Issues: **0 P0, 0 P1, 0 P2, 6 P3**
- Top items:
  1. [P3] Avatar tap target is a bare `GestureDetector`: no focus, no ripple, so keyboard and switch users cannot reach it.
  2. [P3] "Log out" and "Remove photo" act on one tap with no confirmation.
  3. [P3] Photo upload progress is a bare `LinearProgressIndicator` with no semantics label.
- Next steps: one emulator pass (TalkBack through Profile, avatar sheet, Edit, Change password; 1.3x font; landscape), then the P3 polish.

## Detailed Findings by Severity

**P0, P1, P2:** None.

**P3**
- **[P3] Avatar is not focusable and has no touch feedback** (`sf_avatar.dart:73-75`): `Semantics(onTap:)` makes it reachable by TalkBack, but `GestureDetector` gives no focus node, no ripple and no focus ring, so Switch Access, keyboard and D-pad users cannot activate it, and sighted users get no pressed state. The 80dp hit area is fine. Use `InkResponse`/`InkWell` (circular) inside `Material`. Category: Accessibility. `/impeccable harden`
- **[P3] Log out is one tap, no confirmation** (`profile_screen.dart:58-63`): the last row sits directly under FAQ; a mis-tap signs the student out (cart state and session lost, re-login needed). Recoverable, so not P2. Add a confirm dialog or keep as a product decision. Category: Conformance / UX. `/impeccable clarify`
- **[P3] Remove photo has no confirmation or undo** (`avatar_sheet.dart:100-110`): destructive-coloured, 56dp, adjacent to "Take photo". Add an undo snackbar action or confirmation. `/impeccable harden`
- **[P3] Upload progress is silent to TalkBack** (`avatar_sheet.dart:95`): `LinearProgressIndicator()` has no `semanticsLabel`; rows go disabled with no spoken reason. Add `semanticsLabel: 'Uploading photo'`. The success/failure paths are fine (snackbar, live-region banner). Category: Accessibility. `/impeccable harden`
- **[P3] Avatar image decoded at full size** (`sf_avatar.dart:57-63`): `Image.network` without `cacheWidth` decodes the full upload for an 80dp disc; harmless on one image, relevant if the avatar is reused in lists. Pass `cacheWidth: (size * devicePixelRatio).round()`. Category: Performance. `/impeccable optimize`
- **[P3] Literal sizes outside the tokens** (`sf_avatar.dart:13` size 80, `:84-95` badge offset -2, padding 6, `iconSm - 4`, `size * 0.36`; `avatar_sheet.dart:87,108` `minTileHeight: 56`; `profile_screen.dart:57` `Divider(height: 32)`): move to `SfSizes`/`SfSpacing`. `/impeccable polish`

Checked and not findings: the avatar initials use `TextScaler.noScaling` deliberately so the letters stay inside the disc (decorative; the name beside it scales); `SfListRow` merges icon, label, value into one node with `excludeSemantics` and 48dp minimum, and wraps at 200%; the "Email can't be changed here" field is a disabled `SfTextField` with helper text (disabled text is contrast-exempt and the reason is stated); the confirm-password field is re-checked on every new-password edit (`change_password_screen.dart:136-139`), which `AuthField.onChanged` guards so it only re-validates once an error shows.

## Patterns & Systemic Issues
- **Device verification still lags code verification** (SF-P1 to P6): TalkBack, landscape and Dynamic Color were not run for any phase. The profile tests do cover dark at 200%, which closes the "no dark test" P3 carried through P5 for these screens.
- **Semantics tests assert strings and flags, not the TalkBack experience** (carried).
- **Custom tap surfaces built on `GestureDetector`** (avatar): the design system's other tappables use `InkWell`; keep new components on Ink widgets so focus and feedback come for free.

## Positive Findings
- `SfListRow` is a small, reusable settings row: 48dp minimum, value spoken with the label, destructive variant by colour and absence of chevron (not colour alone: icon and label differ too).
- The avatar is one labelled button that does not merge into the name beside it; initials fallback covers loading and error.
- Forms reuse the auth pattern: validation on blur then live, first invalid field focused, server field errors under the field, banner as a live region, double-submit guarded, phone optional with a stated rule.
- Stats are non-blocking: skeleton while loading, nothing on failure, pull-to-refresh retries.
- Sheets guard against dismissal mid-upload (refs read before awaits, `mounted` checks), keep the picker cancel silent, and snackbar after pop.
- Appearance applies at once, shows the current value on the row, and honours system default.
- 200% text in dark mode on a 360dp phone is a real test across all screens.

## Recommended Actions
1. **[P3] `/impeccable harden`**: ink/focus on the avatar; `semanticsLabel` on the upload bar; undo or confirm for Remove photo.
2. **[P3] `/impeccable clarify`**: decide on a Log out confirmation.
3. **[P3] `/impeccable optimize`**: `cacheWidth` on the avatar image.
4. One emulator pass (TalkBack, 1.3x font, landscape, Dynamic Color), then re-run `/impeccable audit`. End with `/impeccable polish` (tokens for literal sizes).
