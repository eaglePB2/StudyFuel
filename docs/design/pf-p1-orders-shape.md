# PF-P1 Orders: design brief (impeccable shape)

Mode: **Operate**. Surface: merchant Orders screen + pickup scanner. Visual authority: the existing StudyFuel world (`ThemeExtension` tokens, `Sf*` components, Inter, order status colours). No new visual world; no DESIGN.md exists. Assumptions were made without an interview (no user available to the task session); the manager can correct them.

## 1. Job and audience
A stall cook at a hot counter, phone or tablet propped 60-100 cm away, hands busy, glancing between pan and screen. They need: what to cook next, one tap to move it forward, a loud cue when a new paid order lands, and a fast handover check when a student shows a QR.

## 2. Outcome
- Glance test: from arm's length, read the oldest order's code, items and next action in under 2 s.
- Every status change is one tap, no confirmation dialog (it is forward-only and recoverable by the server's 422 refresh).
- Handover is one scan (or six typed characters) and a result the cook can read without leaning in.

## 3. Direction
- **Queue as a stack of big cards, oldest first** (server order). No grid, no dense table. Phone: single column. Wide (>= 600 dp): two columns of cards; no master/detail (the shell's `twoPane` for Orders is turned off since there is no detail screen in PF-P1).
- **Card anatomy** (top to bottom): status pill + age since paid ("12 min ago", amber/`pending` tone past 10 min is NOT added: the server owns no SLA, so age is plain text) on one row; the order **code large** (`SF-7K3Q9P`, headline size, tabular, `Semantics` reads it character by character); customer first name + initial; items as a list, **quantity first and bold** ("2 x Nasi Lemak Ayam"), never truncated (wrap, no ellipsis); then the **one primary action** as a full-width button, 56 dp high, status-coloured (`paid` Start preparing, `preparing` Mark ready, `ready` Hand over).
- "Hand over" on a `ready` card opens the scanner (same route as the app-bar Scan), so the QR proof is not bypassed. The scanner is not prefilled; the cook scans or types the code. Result sheets are identical.
- Status colours come from `OrderStatus.colors(SfColors)`; never red (reserved for errors).
- **Segments**: Active / History as a Material 3 `SegmentedButton` (or existing `SfChip` row if that is the repo pattern), under the app bar, 48 dp tall. Active shows a count badge.
- **App bar**: title "Orders"; actions: Mute toggle (icon, 48 dp, tooltip + Semantics "Sound on/off"), **Scan** as an icon+label tonal button ("Scan") always visible, not buried in an overflow. The scan affordance in the bar is the only Scan entry point; no FAB (the primary action on screen is the card's own).
- **New-order alert**: banner at the top of the list (not a snackbar: it must persist until seen) reading "New order SF-XXXXXX" or "3 new orders", with a dismiss action; sound + vibration fire once per newly seen paid id. New cards get a brief highlight (tinted surface, no motion beyond a 200 ms fade; honour reduced motion).
- **History**: compact rows (code, customer, items summary, handed-over time), no actions. Loaded on open and on pull-to-refresh, paged (reuse `PagedNotifier` pattern).
- **Feedback on action**: the tapped button shows an inline progress indicator and is disabled; other cards stay tappable. Errors show an inline `SfInlineBanner` on that card or a snackbar (transient). On 422 `invalid_transition`: silently refresh the list, snackbar "Order already moved on".

## 4. Scanner (full-screen, pushed route `/merchant/scan`, outside the shell)
- Camera fills the screen under a transparent app bar with a Close (back) action and a torch toggle (if the camera has one). A square viewfinder frame, instruction line "Scan the student's pickup QR" in a dark scrim pill (white text, >= 4.5:1).
- Bottom: a **"Type code instead"** button, 56 dp, always visible (also the escape when the camera is unusable).
- Permission: before first use show a rationale panel ("StudyFuel uses the camera only to scan pickup codes") with "Allow camera" + "Type code instead". On denial: explain, offer "Open settings" (permanent denial) and "Type code instead". The cook is never stuck.
- Payload rule: must start with `studyfuel:pickup:`, else a transient inline message "Not a StudyFuel pickup code", scanning continues (debounce so one bad frame doesn't spam).
- Typed-code sheet: `SfCodeInput`-style six-character uppercase field with fixed prefix label `SF-`; submit enabled at exactly 6 chars; sends it without `SF-`.
- **Result sheets** (modal bottom sheets, scanner stops after any result; sheet has "Scan next" primary and "Done"):
  - 200 **Handed over**: success tone (collected colour), big code, customer, items.
  - 422 `already_collected`: warning tone, "Already handed over at <time>", code, customer, items from `order`.
  - 404: "No order with that code at your stall", neutral/error tone, "Try again".
  - Other errors (network, throttled 429, 5xx): error sheet with retry.
- No haptics beyond the new-order alert (a short success tick on 200 is allowed).

## 5. States
Orders: loading (3 `SfSkeleton` cards), empty active ("No orders waiting" + "New paid orders appear here automatically"), empty history, error (`SfErrorState` with retry; keep stale cards on poll failure, show a thin "Offline, retrying" banner), populated 1..~30 cards. Mute persisted in `shared_preferences`. First load after opening never alerts.

## 6. Accessibility
48 dp minimum everywhere, primary actions 56 dp; each card one merged `Semantics` node ("Order SF-7K3Q9P, preparing, Aina R., 2 Nasi Lemak Ayam, 1 Teh Tarik, 12 minutes ago") with the action as its own node; text scale to 200% (cards grow, nothing clipped, no fixed heights); dark mode through tokens; the status is never colour-only (pill carries the label); alert banner uses a live region.

## 7. Boundaries and open decisions
- Untouched: student screens, auth, router refresh-on-real-redirect-change fix, `kotlin.incremental=false`.
- Menu tab stays the placeholder. Profile tab reuses SF-P6 screens, role-aware (no student stats line, no FAQ).
- New `Sf*` components only when reused (candidate: `SfPartnerOrderCard`, `SfResultSheet`); each in Widgetbook, one widget per file, `const` ctors.
- Sound: original generated WAV (script committed), licence note in assets README.
- Open for the manager: the contract does not say what the card's "Hand over" does; this brief makes it open the scanner.
