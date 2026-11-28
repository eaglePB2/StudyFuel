# Impeccable audit (native Android / Flutter): SF-P2 Auth screens and form components

Evidence: source only. Read in full: the six auth screens (`login`, `register`, `verify_email`, `forgot_password`, `reset_password`, `splash`), `auth_field`, `auth_banner`, `auth_validators`, `auth_messages`, `SfCodeInput`, `SfInlineBanner`, `SfFormScaffold`, `SfFieldError`, `SfTextField`, `SfButton`, the profile logout, the router and redirect, theme and tokens, `AndroidManifest.xml`, and the test files for the form components, the contrast test and the auth screens. No emulator or TalkBack session was run for this audit; no screenshots were taken; nothing was profiled. Contrast ratios not covered by `test/core/theme/contrast_test.dart` were computed by hand from the token hex values (WCAG relative luminance). Rendering behaviour of Flutter's `Opacity` and `Semantics` is stated from the framework's documented behaviour, not observed on a device, and is marked "unverified on device" where it matters.

## Audit Health Score

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 2 | `SfCodeInput` exposes a text-field node with no actions; a TalkBack user may not be able to focus it (Reset screen) |
| 2 | Performance | 3 | Nothing heavy; whole-screen `setState` per keystroke-after-error and per countdown tick is harmless at this size |
| 3 | Appearance & Theming | 4 | Tokens throughout, no raw hex in screens, dark first-class; only a transparent literal and spacing literals |
| 4 | Platform Conformance | 3 | Predictive Back is not enabled at all (manifest flag and theme builder both absent) |
| 5 | Adaptivity | 2 | Pinned, non-scrollable action area starves the body when the keyboard, landscape or large text is combined |
| **Total** | | **14/20** | **Good: address the weak dimensions** |

## Platform Conformance Verdict
**Pass with one gap: reads as a native Material 3 Android app.** FilledButton / OutlinedButton / TextButton, Material text fields with an outlined filled style, `BackButton` in a top app bar, inline banners (not toasts), `IconButton` with tooltip for the password toggle, Material icons only, edge-to-edge with `SafeArea` and `adjustResize`, no Cupertino or web-shaped controls, no hover affordances. System Back is never hijacked on auth routes (no `PopScope` on them; the router redirect decides). The gap: `android:enableOnBackInvokedCallback` is missing from the manifest and the theme has no predictive-Back page transition, so the Android 14+ back preview does not run on any auth route. The P1 audit listed this as "not verified"; reading the manifest now confirms it is absent.

## Executive Summary
- Audit Health Score: **14/20 (Good)**
- Issues: **0 P0, 3 P1, 6 P2, 5 P3**
- The visual layer is strong (tokens, contrast, 48dp, no colour-only errors, icon plus text). The weak spots are screen-reader operation of the code input, how the layout behaves when space gets tight, and the still-missing predictive Back.
- Top issues:
  1. [P1] `SfCodeInput`: the real field is under `Opacity(0)` (dropped from the semantics tree) and the wrapper node is flagged `textField` with no tap, focus or set-text action. On the Reset screen (no autofocus) a TalkBack user may have no way to put input focus in the code field. Unverified on device.
  2. [P1] `SfFormScaffold` pins the action area in a plain, non-scrolling `Column`. Verify has three stacked buttons plus a banner and auto-opens the keyboard; in landscape, or at 2.0x text with the keyboard up, the scrolling body gets zero or negative height and the form is unreachable or the page overflows.
  3. [P1] Predictive Back is not enabled (manifest flag absent, no `PredictiveBackPageTransitionsBuilder`).
  4. [P2] The code field disables the long-press selection toolbar, so paste only works through the keyboard's clipboard chip, contradicting the doc comment.
  5. [P2] Resend countdown rewrites the button label every second; a focused TalkBack node may re-announce it each tick.
- Next steps: fix the three P1s, then run one TalkBack plus landscape plus 2.0x pass on an emulator and re-run this audit.

## Detailed Findings by Severity

### P1
**[P1] Code input may not be operable with TalkBack**
- Location: `app/lib/core/components/sf_code_input.dart:182-191` (wrapper `Semantics(label, textField: true)`; `Opacity(opacity: 0, child: field)` at :189); used by `reset_password_screen.dart:170-178` and `verify_email_screen.dart:154-164`
- Category: Accessibility
- Impact: Flutter's `RenderOpacity` skips a fully transparent child when building semantics, so the actual `TextField` (with its focus, tap and set-text actions) is not in the accessibility tree. What remains is a node flagged as a text field that has a label but no actions. On Verify, `autofocus: true` gives the field input focus on arrival, so typing probably works. On Reset there is no autofocus (focus arrives only via the email field's Next action); a TalkBack user who swipes to "Code from your email" and double-taps may get nothing. The existing test (`sf_code_input_test.dart:129-143`) asserts only the `isTextField` flag and the label, so it passes either way. Unverified on device.
- Guideline: Material / Android accessibility: every interactive control exposes an accessible name, role and an activation action; a custom input must forward focus to its real field.
- Recommendation: keep the real field in semantics (`Opacity(opacity: 0, alwaysIncludeSemantics: true)`, or make it transparent by colour only and drop `Opacity`), and put the label on that single node via `Semantics(label:, child: field)` with `ExcludeSemantics` kept on the cells. Alternatively give the wrapper `onTap: _focus.requestFocus` and `focusable: true`. Add a semantics test that asserts a tap or focus action exists, then confirm with TalkBack. Also expose the entered digit count as the node `value`, not only in the label.
- Suggested command: /impeccable harden

**[P1] Pinned action area is not scrollable: body starves under keyboard, landscape or large text**
- Location: `app/lib/core/components/sf_form_scaffold.dart:61-131` (`Column` of `Expanded(SingleChildScrollView)` plus a fixed `Padding(Column(banner, actions))`); worst case `verify_email_screen.dart:132-152` (banner + 3 buttons) with `SfCodeInput(autofocus: true)` at :157
- Category: Adaptivity / Accessibility
- Impact: the keyboard opens immediately on Verify. Rough budget on a 360dp-high landscape phone: keyboard about 190dp leaves about 170dp for body plus actions, but the actions alone are about 190dp (3 x 48dp buttons, 16dp gaps, banner, padding), so the `Expanded` gets nothing and the title, code cells and subtitle are off-screen or the Column overflows. The same collapse happens in portrait at 2.0x text on a short phone (buttons grow to two lines, banner grows, keyboard about 280dp). PRODUCT.md requires text scale 2.0 without clipping; the scaffold test (`sf_form_scaffold_test.dart:39-50`) covers 2.0x and the keyboard separately, never together, and has no landscape case. The user is mid-task and one-handed, so the verify and login failure paths are exactly where this bites.
- Guideline: Material layout and window insets: content must remain reachable above the IME in every orientation; reflow, never clip, at large text.
- Recommendation: make the action area part of the scroll view when the free height is small (e.g. `LayoutBuilder` or `CustomScrollView` with `SliverFillRemaining(hasScrollBody: false)` holding the actions, which pins them on tall screens and scrolls them on short ones). Add widget tests at 360x640 with a 280dp inset at 2.0x, and at 640x360 with a 190dp inset, for Verify and Register.
- Suggested command: /impeccable adapt

**[P1] Predictive Back not enabled on any route**
- Location: `app/android/app/src/main/AndroidManifest.xml:9-15` (no `android:enableOnBackInvokedCallback="true"` on `<activity>` or `<application>`); `app/lib/core/theme/sf_theme.dart:76-81` (no `pageTransitionsTheme`)
- Category: Conformance
- Impact: on Android 14+ the back-swipe preview (peek of the previous screen) does not appear on Register, Forgot, Reset or anywhere else; Back still works but looks like a pre-Android-13 app. Carried over from the SF-P1 audit, where it was "not verified"; it is now confirmed absent. `test/android_manifest_test.dart` only checks the INTERNET permission.
- Guideline: Android: support the predictive Back gesture; Material motion for page transitions.
- Recommendation: add the manifest flag, set `PageTransitionsTheme` for `TargetPlatform.android` to `PredictiveBackPageTransitionsBuilder`, assert the flag in the manifest test, and check the gesture on an Android 14+ emulator.
- Suggested command: /impeccable harden

### P2
**[P2] Code field blocks paste from the selection toolbar**
- Location: `app/lib/core/components/sf_code_input.dart:159` (`enableInteractiveSelection: false`), doc comment :8-11
- Category: Accessibility / Conformance
- Impact: the class comment promises paste works, but long-press shows no toolbar, so only Gboard's clipboard suggestion chip can paste an emailed code. Users on other keyboards must retype six digits. The digits-only formatter (:154) already cleans pasted input, so the restriction buys nothing. Also, `AutofillHints.oneTimeCode` (:152) helps SMS codes, not emailed ones.
- Recommendation: remove `enableInteractiveSelection: false`; hide only the cursor and handles visually.
- Suggested command: /impeccable harden

**[P2] Resend countdown rewrites the button label every second**
- Location: `app/lib/features/auth/verify_email_screen.dart:140` (`'Resend in $_secondsLeft s'`), ticker at :51-55
- Category: Accessibility
- Impact: TalkBack tends to re-read a focused node whose text changes, which can mean a spoken update each second for 60 seconds. The label never announces when the button becomes available again. The disabled state at 0 s is silent.
- Recommendation: keep the visible text ticking but give the button a stable semantics label ("Resend code, available in about a minute") and announce "Resend code is available" once at zero (`SemanticsService.announce` or a live region).
- Suggested command: /impeccable harden

**[P2] Splash: unlabeled spinner, non-live error, no SafeArea**
- Location: `app/lib/features/auth/splash_screen.dart:19-32`
- Category: Accessibility / Conformance
- Impact: a TalkBack user cold-starting the app hears nothing while the session is checked (`CircularProgressIndicator` has no `semanticsLabel`). The startup-error branch is a bare centred `Text` (default style, no icon, no live region), so a failed connection is not announced, and the retry button has no loading state. Raw `EdgeInsets.all(24)` at :23.
- Recommendation: `semanticsLabel: 'Loading'` on the indicator; reuse `SfInlineBanner` (or `SfErrorState`, which already exists) for the error with a live region; give "Try again" `isLoading` while `start()` runs.
- Suggested command: /impeccable harden

**[P2] Field errors are a separate live-region node, not part of the field's semantics (unverified)**
- Location: `app/lib/core/components/sf_text_field.dart:95-97` (`error: SfFieldError(...)`, an `error` widget rather than `errorText`), :118 (`Semantics(label:, textField: true)`)
- Category: Accessibility
- Impact: the live region announces the message when it appears, which covers the submit case. But a user who later swipes back to the field may hear the label with no error state, because the message sits in a different node. Not confirmed on device.
- Recommendation: also pass the message as the field's semantic error (`errorText` for semantics, or `Semantics(validationResult: invalid, hint: error)` on newer Flutter), then check reading order with TalkBack.
- Suggested command: /impeccable harden

**[P2] Large screens: form is top-aligned with the actions detached at the bottom**
- Location: `app/lib/core/components/sf_form_scaffold.dart:44-50` (`Align(topCenter)`), :107-130
- Category: Adaptivity
- Impact: content is capped at 600dp (good, covered by a test), but on an 800dp tablet or a 1200x800 landscape window the short Login form sits at the top while Log in / Create account sit at the very bottom, a long thumb-and-eye jump away from the fields. Phone-shaped layout, centred.
- Guideline: Material adaptive layout: use the extra space deliberately, keep the primary action next to its form.
- Recommendation: above a width or height threshold, place the actions directly under the form inside the capped column and centre the whole block (or use a two-pane with the brand mark on expanded width).
- Suggested command: /impeccable adapt

**[P2] Contrast test misses pairs that auth relies on; no device pass**
- Location: `app/test/core/theme/contrast_test.dart:34-70`
- Category: Theming / Accessibility
- Impact: the test covers on-colour pairs, secondary text and statuses, but not `error` text on `surface` (SfFieldError), `primary` on `surface` (TextButton "Forgot password?"), `onSurfaceVariant` on `surfaceContainerHighest` (hint and label inside filled fields), or the 3:1 non-text rule for `outline` against the field fill and the surface (field borders, code cells). Hand-computed values all pass: error text 6.2:1 light, brand blue on surface about 7.8:1, outline vs `surfaceContainerHighest` about 3.7:1 light and 3.9:1 dark. So no current defect, only an unguarded regression path. The brand green is used correctly as a fill with dark text in the success banner (`sf_inline_banner.dart:29-33`).
- Recommendation: add those pairs with the 4.5:1 text and 3:1 non-text thresholds.
- Suggested command: /impeccable harden

### P3
**[P3] Raw spacing literals in screens and a literal transparent colour**
- Location: `login_screen.dart:127`, `register_screen.dart:144,158,172,189`, `reset_password_screen.dart:164,169,179,196`, `splash_screen.dart:23`; `sf_code_input.dart:163-164` (`Color(0x00000000)` while `SfPalette.transparent` exists)
- Impact: bypasses the 4dp token scale (`SfSpacing.lg`, `xs`, `xl`) and the rule that only token files hold colour values. No visual harm today.
- Suggested command: /impeccable polish

**[P3] Copy: mixed "log in" and "sign in", slash label**
- Location: `verify_email_screen.dart:147` ("Log out / use another account"), `auth_messages.dart:9,36` ("Please sign in again") versus the "Log in" buttons and "Password updated. Log in." (`login_screen.dart:43`)
- Impact: two verbs for one action; the slash label reads like a UI note and wraps to two or three lines at large text. Tone is otherwise direct and consistent ("Enter your email.", "Use at least 8 characters.", the neutral "If an account exists" note).
- Recommendation: standardise on "Log in" and use "Use a different account" for the verify escape hatch.
- Suggested command: /impeccable clarify

**[P3] Reset code label is read twice and styled differently**
- Location: `reset_password_screen.dart:165-168` (visible `Text('Code from your email')` not excluded from semantics) with `semanticLabel` at :174
- Impact: TalkBack reads the label, then the field's own "Code from your email, 0 of 6 digits". Visually the label uses default `labelLarge` colour while `SfTextField` above-labels use `textSecondary`.
- Recommendation: wrap the heading in `ExcludeSemantics` and share the label style, or let `SfCodeInput` own an optional visible label.
- Suggested command: /impeccable polish

**[P3] Small form-behaviour inconsistencies**
- Location: `sf_code_input.dart:151` plus `verify_email_screen.dart:159` (IME Done only closes the keyboard; no `onSubmitted`, so a short code gives no feedback until Verify is tapped); `reset_password_screen.dart:83` (invalid submit leaves a stale banner, unlike `login_screen.dart:66`); `login_screen.dart:121-123` (autofill hint `email` only; adding `AutofillHints.username` helps password managers match the saved credential)
- Impact: minor friction; none blocks the task.
- Suggested command: /impeccable harden

**[P3] Icon style mix**
- Location: `sf_inline_banner.dart:27-37` and `sf_field_error.dart:23` use legacy `*_outline` glyphs while `sf_text_field.dart:73` uses filled `visibility` / `visibility_off`
- Impact: negligible; all are Material Icons. Worth one pass when the icon set is formalised (Material Symbols outlined, one weight).
- Suggested command: /impeccable polish

## Patterns & Systemic Issues
- **Tests assert structure, not operation.** Semantics tests check labels and flags (`isTextField`, `isHeader`), but not that a screen-reader user can reach or activate a control. The code input slipped through exactly that gap.
- **Space stress is tested one axis at a time.** 2.0x text, keyboard inset and wide width are each tested, never combined, and there is no landscape case. The scaffold's fixed action area is where the combination fails.
- **Device verification still lags code verification** (carried over from SF-P1): Back, TalkBack, landscape and launcher were all code-reasoned here, not exercised.
- Android platform wiring (predictive Back) remains an open item across two audits.

## Positive Findings
- No raw hex in any screen; colour comes from `ColorScheme` and `SfColors`. Brand green appears only as the success-banner fill with dark `onGreen` text. Dark is a first-class scheme with its own token values.
- Errors are never colour alone: `SfFieldError` and `SfInlineBanner` pair an icon with text, both are live regions with the icon excluded from semantics, and a repeated identical error re-announces because the banner is cleared on submit.
- Focus handling is thoughtful: first invalid field is focused on submit (`auth_field.dart:62-71`), server field errors focus the first affected field (:78-103), the code field refocuses after a wrong code, and validation runs on blur then live once an error shows.
- Inputs: correct keyboard types, `TextInputAction.next/done` chains, `AutofillGroup` with email / password / newPassword / name / telephone hints, `textCapitalization.words` for names, password toggle with a 48dp target and a tooltip label.
- Buttons: 48dp minimum from the theme and checked in tests, 8dp gaps, loading state keeps size and the semantic label becomes "Log in, loading", taps ignored while busy.
- No account enumeration on forgot password (neutral copy and flow), reset failures collapse to one message, offline and throttled cases have their own copy, 10 s and 15 s network timeouts keep the splash from hanging.
- Content width is capped at 600dp; keyboard dismisses on scroll drag; heading is a semantic header; wordmark is excluded from semantics so it is not read as content.
- No custom motion on auth screens, so Reduce Motion has nothing to violate; Material default transitions and progress indicators only.
- Logout is reachable from Verify and Profile and always succeeds locally (`session_notifier.dart:98-106`).

## Recommended Actions
1. **[P1] `/impeccable harden`**: make `SfCodeInput` expose the real field (or tap and focus actions) to TalkBack, add an action-level semantics test, then enable predictive Back (manifest flag, `PredictiveBackPageTransitionsBuilder`, manifest test).
2. **[P1] `/impeccable adapt`**: let the action area scroll when height is tight in `SfFormScaffold`; add combined tests (2.0x text with keyboard, landscape with keyboard) for Verify and Register.
3. **[P2] `/impeccable harden`**: re-enable paste in the code field, stabilise the resend label and announce availability, label and live-region the splash states, expose field errors in field semantics, extend the contrast test (error, primary, hint, outline 3:1).
4. **[P2] `/impeccable adapt`**: place the actions under the form on tablet and landscape widths.
5. **[P3] `/impeccable clarify`**: unify "log in" wording and replace the slash label.
6. **[P3] `/impeccable polish`**: spacing tokens, `SfPalette.transparent`, reset label style and double read, icon set, small form inconsistencies. Then re-run `/impeccable audit` after a TalkBack, landscape and 2.0x emulator pass.

## Re-audit (P1 fixes)

Scope: delta re-audit of the three P1s above. **Source read only: no device, emulator or TalkBack pass was done, nothing was profiled.** I did run the five touched test files (`sf_code_input_test`, `sf_form_scaffold_test`, `tight_layout_test`, `theme_test`, `android_manifest_test`); all pass. Statements about TalkBack, selection handles and the back preview come from reading Flutter framework behaviour and are marked "unverified on device".

### P1 status
| P1 | Status | Basis |
|----|--------|-------|
| Code input operable with TalkBack | **Fixed (code level)** | `Opacity(0)` is gone. The real `TextField` stays in the semantics tree under `Semantics(label: ..., child: field)` (`sf_code_input.dart:187-193`) and the cells sit in `ExcludeSemantics` (:183), so the field is named once. The new test ("exposes tap, focus and setText") asserts tap and focus actions, setText after focus, one labelled node, and that setText `123456` fills the controller and fires `onCompleted`. This closes the "tests assert structure, not operation" gap for this component. Needs one TalkBack confirmation. |
| Pinned action area starves the body | **Fixed (code level)** | One `SingleChildScrollView` with `ConstrainedBox(minHeight: viewport - padding)`, `IntrinsicHeight` and `Spacer` (`sf_form_scaffold.dart:64-131`). The Spacer takes the slack when there is room; when content is taller, slack is 0 and everything, actions included, scrolls. The padding arithmetic is right (top xl, bottom lg), and the `LayoutBuilder` sits inside `SafeArea` and the Scaffold body, so the keyboard inset is already removed from `maxHeight`. `tight_layout_test.dart` covers 2.0x text plus 280dp keyboard and 800x360 landscape plus keyboard, with an overflow check and an in-viewport check. See N1: the Register 2.0x case does not actually test Register. |
| Predictive Back not enabled | **Fixed (code level)** | `android:enableOnBackInvokedCallback="true"` on `<application>` (`AndroidManifest.xml:4`); `PageTransitionsTheme` maps `TargetPlatform.android` to `PredictiveBackPageTransitionsBuilder` (`sf_theme.dart:81-85`); both asserted by tests. Auth routes have no `PopScope` (only the student and merchant shells do). Login to Register and Login to Forgot use `context.push`, so the pushed page pops with the preview; the root auth route hands Back to the system (app exit), as before. The gesture itself is unverified on an Android 14+ device. |

### Regression hunt (checked, no defect found)
- **IntrinsicHeight with unbounded children:** the form `children` and `actions` are laid out inside `IntrinsicHeight`. No `LayoutBuilder` or lazy list exists in the auth forms (grep: the only `LayoutBuilder`s are the scaffold's own, outside the intrinsic subtree, and `sf_app_shell`). `SfCodeInput`'s `Stack` takes its intrinsics from the non-positioned `Row`; the `Positioned.fill` field is ignored, so no assert. The 14-field scaffold test passes. Cost is one extra intrinsic pass over a shallow column per layout: negligible here. Future risk: any child that uses `LayoutBuilder` would throw inside it.
- **Spacer when content exceeds the viewport:** resolves to 0 height; a fixed `lg` gap remains. No overflow.
- **Keyboard insets, actions reachable:** yes, by scrolling (tested). `keyboardDismissBehavior: onDrag` kept.
- **Double-read of the code label:** inside the component it is now one node. The Reset screen's visible `Text('Code from your email')` (`reset_password_screen.dart:165-168`) is still not excluded from semantics, so the earlier P3 stands (not caused by the fix).
- **Paste:** `enableInteractiveSelection: false` is gone, so the earlier P2 (paste from the toolbar) is resolved in code. It is also the source of N2.

### New findings
**[P2] N1: Register test at 2.0x text never reaches the Register screen (false pass) — FIXED**
- Status: Fixed. The test now scrolls to the link before tapping, asserts Register-only content (`Create your account` present, `Forgot password?` absent), and uses `ensureVisible` instead of `scrollUntilVisible` (a no-op inside a `SingleChildScrollView`, which builds all children). Landscape keyboard is 240dp: 280dp leaves ~80dp of body, less than one 48dp button. Fail-before check: against the pre-fix pinned scaffold (`9134333`) both landscape cases fail (overflow), against the current one all four pass. The 2.0x-text cases pass on both, so only the landscape cases guard the scaffold fix.
- Location: `app/test/features/auth/tight_layout_test.dart:73-83`
- Evidence: running the file prints a `tap()` warning: the Login screen's "Create account" button is at y=868 on an 800-high view, outside the render tree, so `tester.tap` misses and the app stays on Login. The test then checks "Create account" on Login (a lone widget, so `.last` is the same one) and passes. The 2.0x plus keyboard check of the longest form (Register) is therefore not covered. The landscape variant appears to tap through.
- Fix: `ensureVisible` or `scrollUntilVisible` before the tap, then assert the location is `Routes.register` and that a Register-only widget (name field) is present.

**[P2] N2: Selection handles and toolbar are now reachable on the invisible field (unverified on device)**
- Location: `sf_code_input.dart:145-173, 187-193`
- Impact: with interactive selection back on, a long-press or double-tap on the cells starts a selection. `DefaultSelectionStyle` and `cursorColor` make only the highlight and caret transparent. The Material Android handle colour comes from `TextSelectionTheme.selectionHandleColor`, falling back to `colorScheme.primary`, and nothing sets it (no `textSelectionTheme` anywhere in `lib/`). So a primary-coloured drop handle and the toolbar can appear anchored to the invisible text line, detached from the cells. Paste works but looks odd.
- Recommendation: wrap the field in `TextSelectionTheme` with a transparent `selectionHandleColor`, or supply `selectionControls` that draw no handles while keeping the toolbar; then check on a device. Use `SfPalette.transparent` for the literal (existing P3).

**[P3] N3: Digits exposed as field value, label changes every keystroke**
- The real field now exposes its text as the semantics value, so TalkBack can speak "Code from your email, 3 of 6 digits, 123". Probably good for an OTP, but the label also changes per digit, so a focused node may re-announce. Decide the intent (digits as value, count as hint). Unverified on device.

**[P3] N4: Primary action is below the fold while typing with the keyboard up**
- Accepted trade-off of the single-scroll design. On Verify with the keyboard open on a short screen, "Verify" needs a scroll, and IME Done only closes the keyboard (existing P3, `verify_email_screen.dart:159`). Submitting or advancing from `onCompleted` would remove the step.

**[P3] N5: Taps inside the cells move the caret**
- The whole stretched field is hit-testable, so a tap can place the caret mid-string and the next digit is inserted there. Cells are index-mapped, so digits shift with no visible caret to explain it. Low likelihood; consider forcing the selection to the end on change.

Still open from the first audit (unchanged): P2 resend countdown label, splash states, field-error semantics, large-screen action placement, contrast test gaps; P3 copy, spacing literals, Reset label duplicate and style, icon set.

### Re-scored
| # | Dimension | Before | After | Key Finding |
|---|-----------|--------|-------|-------------|
| 1 | Accessibility | 2 | 3 | Code input is a real, named, actionable node and test-proven; N2 and N3 unverified, Reset label double-read, resend and splash announcements open |
| 2 | Performance | 3 | 3 | `IntrinsicHeight` is safe here and cheap; nothing else changed |
| 3 | Appearance & Theming | 4 | 4 | Unchanged; transparent literal still bypasses `SfPalette.transparent` |
| 4 | Platform Conformance | 3 | 4 | Predictive Back wired and test-guarded; device check pending |
| 5 | Adaptivity | 2 | 3 | Tight height no longer clips; large-screen action placement (P2) and the weak Register test (N1) keep it from 4 |
| **Total** | | **14/20** | **17/20** | **Good** (18 is Excellent) |

Counts now: 0 P0, 0 P1, 7 P2 (5 original still open, plus N1 and N2; the paste P2 is resolved), 8 P3 (5 original, plus N3, N4, N5).

This re-audit is a source read plus a unit and widget test run. No device, emulator or TalkBack pass was done. Fixing N1 and N2, then one TalkBack, landscape, 2.0x and Android 14+ back-gesture pass, would justify 18 or more.
