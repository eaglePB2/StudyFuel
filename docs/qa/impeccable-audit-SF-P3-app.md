# Impeccable audit (native Android / Flutter): SF-P3 Browse screens and components

Evidence: source read plus the test runs reported in this session. I read in full: `search_screen`, `search_tags_section`, `home_screen`, `home_partners_section`, `food_details_body`, `merchant_details_body`, and the components `sf_info_row`, `sf_status_pill`, `sf_hours_table`, `sf_food_card`, `sf_merchant_card`. I did not re-read the remaining small helpers (`browse_*` state views, `food_merchant_row`, `sf_rating_badge`, `sf_section_header`), the router or `redirect.dart`; those rest on the QA report (`docs/qa/QA-SF-P3-APP/SF-P3-APP-100-Report.md`) and the tests. No emulator, TalkBack or device pass was done and nothing was profiled. Statements about TalkBack and Flutter web semantics come from reading framework behaviour or from the e2e run, and are marked "unverified on device" where it matters. The impeccable context launcher was not available in this worktree; PRODUCT.md and the SF-P2 audit were read directly.

> **Re-audit status (second pass):** the three P2s below are fixed in source and re-checked; see "Re-audit (P2 fixes)" at the end. The sections that follow are the first-pass findings, kept for the record; each fixed item is marked FIXED. Current score: **17/20, 0 P0, 0 P1, 0 P2, 6 P3.**

## Audit Health Score (first pass)

| # | Dimension | Score | Key Finding |
|---|-----------|-------|-------------|
| 1 | Accessibility | 3 | Cards, rows and pills are single labelled nodes, but `SfInfoRow` may not speak its value (e2e: empty value on web) |
| 2 | Performance | 3 | Search accumulates pages in a non-lazy `ListView(children)`; fine at campus scale, unbounded by design |
| 3 | Appearance & Theming | 4 | Tokens and theme roles throughout; no raw hex; status never colour alone |
| 4 | Platform Conformance | 4 | M3 app bar, back button, chips, pull-to-refresh; routes pushed over the shell, no `PopScope` on them, so predictive Back applies |
| 5 | Adaptivity | 3 | Scrolls at 2.0x and landscape (tested); search keyboard plus large text is not tested together |
| **Total** | | **17/20** | **Good** (18 is Excellent) |

## Platform Conformance Verdict
**Pass: reads as a native Material 3 Android app.** Top app bar with `BackButton`, `FilterChip` multi-select with a check, `RefreshIndicator`, inline error states with a retry button (no toasts), Material icons only, no hover affordances, no custom global navigation. The student shell keeps its own `PopScope` (unchanged); the new `/search`, `/merchants/:id` and `/foods/:id` routes are top-level, pushed over it, with no `PopScope`, so the Android 14+ back preview applies (flag and theme were added in P2). The gesture itself is unverified on a device.

## Executive Summary
- Audit Health Score: **17/20 (Good)**
- Issues: **0 P0, 0 P1, 3 P2, 5 P3**
- The scan and glance design holds: open and closed, sold out and rating are text plus icon, prices are tabular, targets are 48dp (chips use `MaterialTapTargetSize.padded`), each card is one named, tappable node, and the add-to-cart slot is a reserved space, not a fake button.
- Top issues:
  1. [P2] `SfInfoRow`: the `SelectableText` value inside `MergeSemantics` exposed an empty value on Flutter web in the e2e run. A screen reader may announce "Phone" without the number.
  2. [P2] Search sends any length of `q`; the contract caps it at 100 characters (QA `SF-P3-SRCH-101`). A long paste turns a typing mistake into an error screen.
  3. [P2] The search list is a plain `ListView(children)`, so every loaded page stays built; infinite scroll never recycles.
- Next steps: fix the three P2s, run one TalkBack plus landscape plus 2.0x plus Android 14 back-gesture pass on an emulator, re-audit.

## Detailed Findings by Severity

### P2
**[P2] Contact value may not be announced — FIXED (see re-audit)**
- Location: `app/lib/core/components/sf_info_row.dart:24-48` (`MergeSemantics` around label `Text` and `SelectableText(value)`), used by `merchant_details_body.dart:66-83`
- Category: Accessibility
- Impact: the e2e run (Flutter web) showed the merged node as a disabled textarea with `aria-label="Phone"` and an empty value, so the number is only painted. On Android, a `SelectableText` merges as a read-only text node; whether TalkBack then reads label and value is unverified on device. Phone, email and address are the only reason to open the contact block, so a silent value defeats it.
- Guideline: Material / Android accessibility: every control or datum exposes its name and its value.
- Recommendation: put the value in the semantics explicitly: `Semantics(label: '$label: $value', excludeSemantics: true)` around the row, and keep `SelectableText` for sighted copy (inside `ExcludeSemantics`). Add a semantics test asserting the merged label contains the value (the existing component test only checks the label).
- Suggested command: /impeccable harden

**[P2] Search query has no 100-character cap — FIXED (see re-audit)**
- Location: `app/lib/features/browse/search_screen.dart:83-87` (`SfSearchBar(onChanged: notifier.setQuery)`); contract `docs/api/browse-v1.md` (`q` max 100)
- Category: Adaptivity / robustness (QA `SF-P3-SRCH-101`)
- Impact: a pasted long string is sent as is. A server that validates length returns 422, the screen shows its generic error with a Retry that repeats the same request.
- Recommendation: cap input with `LengthLimitingTextInputFormatter(100)` on the field (or trim in the notifier), and test it.
- Suggested command: /impeccable harden

**[P2] Search results are not virtualised — FIXED (see re-audit)**
- Location: `app/lib/features/browse/search_screen.dart:142-170` (`ListView(children: [... for f in state.items ...])`)
- Category: Performance
- Impact: `ListView(children)` builds every child. Infinite scroll appends pages, so a user who scrolls through a few hundred foods keeps them all built and laid out, and each card has a nested `Card` plus `InkWell`. Harmless at today's seed size; the pagination exists exactly so the list can be long.
- Recommendation: `ListView.builder` (or slivers) with header, results and footer as indexed items; keep `loadMore` on the scroll controller.
- Suggested command: /impeccable optimize

### P3
**[P3] "Clear filters" shown when nothing is set** (`search_screen.dart:108-114`, QA `SF-P3-SRCH-105`): the no-results state always offers the action, so with no query and no tags (empty catalogue) the button does nothing visible. Show it only when a query or tag is active. `/impeccable clarify`

**[P3] Cards ignore `image_url`** (`sf_food_card.dart:75`, `sf_merchant_card.dart:53`, QA `SF-P3-CORE-102`; the food page uses `Image.network` without `cacheWidth`/`cacheHeight` at `food_details_body.dart:101-107`). No seed image exists yet, so no visible harm; when images arrive the list cards will not show them and the hero decodes at full size. `/impeccable polish`

**[P3] Search entry is at the top of Home** (`home_screen.dart:39-50`): for a one-handed user the most important first tap (search) is the farthest from the thumb, while the bottom bar carries nothing for search. It is the conventional place and works; consider a taller tap target or moving it lower only if testing shows reach problems. `/impeccable critique`

**[P3] One card per screen at 2.0x text on the partner row** (`home_partners_section.dart:76-80`): the card width scales with text but is clamped to the screen width, so at large text the row shows one full-width card and no hint that it scrolls. Content stays reachable. `/impeccable adapt`

**[P3] Pull-to-refresh on Search clears the list while loading** (QA part-1 note: `refresh()` clears items): the user loses their scroll position and sees a skeleton instead of the old results with a spinner. Keep items until the first page returns. `/impeccable polish`

## Patterns & Systemic Issues
- **Device verification still lags code verification** (carried over from SF-P1 and SF-P2): TalkBack, the Android 14 back preview and landscape were reasoned from source, tests and a web run, not exercised on an emulator.
- **Combined stress is better than in P2 but not complete**: Home, Food, Merchant and Search are tested at 2.0x, landscape and both together; Search with the keyboard open at 2.0x and landscape (autofocus opens it at once) is not covered.
- **Semantics tests assert labels more than values**: the `SfInfoRow` gap is the same pattern the P2 audit named.

## Positive Findings
- One merged, labelled, tappable node per card (`sf_food_card.dart:153-160`, `sf_merchant_card.dart:34-40`), with the add button kept operable when `onAdd` is present; P3 never passes it, and no add-to-cart control exists anywhere in browse.
- Status is icon plus text everywhere (`sf_status_pill.dart`), including sold out; closed stalls get a quieter name using a tested secondary text colour, not opacity.
- The app never computes open state or "today"; the hours table shows only what the server sent, with the break on its own line (`sf_hours_table.dart:38-47`).
- Section-level states: Home sections load, fail and retry independently; every screen has skeleton, typed error with retry, and a friendly 404; non-numeric ids show the 404 without a request.
- Search discipline: debounced input, stale responses ignored, tags as filled-plus-check chips with a padded 48dp target, result count in a live region, keyboard dismissed on drag, content capped at `SfSizes.maxContentWidth`.
- Day column and cards scale with the text scale (`sf_hours_table.dart:20`, `home_partners_section.dart:76`); food page is one scrolling column with room reserved for the P4 bar (`food_details_body.dart:71-75`).
- Tokens only: no raw hex or colour literals in the files read; spacing from `SfSpacing`. Small literals remain (pill icon size 16 and `SfSpacing.sm + 2` at `sf_status_pill.dart:53,59`, skeleton heights in `search_screen.dart:97-101`); not worth a finding.

## Recommended Actions
1. **[P2] `/impeccable harden`**: expose the contact value in `SfInfoRow` semantics with a value-level test; cap `q` at 100 characters.
2. **[P2] `/impeccable optimize`**: build the search results lazily.
3. **[P3] `/impeccable clarify`**: show "Clear filters" only when filters exist.
4. **[P3] `/impeccable polish`**: keep results visible during refresh; apply `cacheWidth` to network images when image URLs exist; wire `image_url` into the cards.
5. Run one emulator pass (TalkBack, landscape, 2.0x, Android 14 back gesture, search with keyboard), then re-run `/impeccable audit`. End with `/impeccable polish`.

## Re-audit (P2 fixes)

Scope: delta re-audit of the three P2s. **Source read of `sf_info_row.dart`, `sf_search_bar.dart` and `search_screen.dart`, plus the QA reaudit (`docs/qa/QA-SF-P3-APP/`, PASS) and the test and e2e runs reported in this session. No device, emulator or TalkBack pass was done; nothing was profiled.** Facts: `flutter analyze` clean (app, widgetbook), `flutter test` 689 of 689, Playwright e2e on a freshly built Widgetbook 65 of 65 and 195 of 195 with `--repeat-each=3`.

### P2 status
| P2 | Status | Basis |
|----|--------|-------|
| Contact value may not be announced | **Fixed (code level)** | `Semantics(container: true, label: '$label: $value', excludeSemantics: true)` (`sf_info_row.dart:24-27`). The e2e run shows Flutter web exposes it as `group "Phone: +60 3 1234 5678"`, so the value is now in the accessible name. Reverting the label to label-only made 3 tests fail (QA SF-P3-CORE-117). TalkBack itself unverified. See N1. |
| Search `q` has no 100-character cap | **Fixed** | Two layers: `LengthLimitingTextInputFormatter(100)` on the field (`search_screen.dart:87-89`, run by `SfSearchBar` because the platform `SearchBar` has no `inputFormatters`) and trim plus clamp by code point in `SearchNotifier.setQuery`. QA found and closed a bug in the first version of the field cap (SF-P3-SRCH-114: stale previous value lost a paste after Clear); the listener-based version (`sf_search_bar.dart:65-92`) skips IME composition, guards re-entry, and its regression tests fail against the old logic. Field counts grapheme clusters, notifier counts code points; the contract does not name a unit (QA SRCH-116, wishlist). |
| Search results not virtualised | **Fixed** | `CustomScrollView` with `SliverList.builder` for results and `SliverToBoxAdapter` for the search field, tags, count, states and footer (`search_screen.dart:146-197`), so the field is never recycled. Controller, load-more trigger, drag-to-dismiss keyboard, refresh and width cap are unchanged. The test now asserts a builder delegate and fails on a non-lazy list (QA SRCH-115). |

### New finding
**[P3] N1: the contact value is announced but cannot be copied by a screen-reader user**
- Location: `sf_info_row.dart:51` (`SelectableText` inside the excluded subtree)
- Impact: the fix made the row one labelled node, which also hides the selectable text from accessibility, so copy through TalkBack is unavailable. Sighted users can still long-press to copy. Announcement was the stated priority and the right trade; a "Copy" custom semantics action would close the gap. Unverified on device.
- Suggested command: /impeccable harden

### Re-scored
| # | Dimension | Before | After | Key Finding |
|---|-----------|--------|-------|-------------|
| 1 | Accessibility | 3 | 3 | Value announced and test-guarded; no TalkBack pass and no copy action keep it from 4 |
| 2 | Performance | 3 | 3 | Search is lazy now; unprofiled, partner row and `Image.network` sizing remain P3 |
| 3 | Appearance & Theming | 4 | 4 | Unchanged |
| 4 | Platform Conformance | 4 | 4 | Unchanged; back gesture still unverified on a device |
| 5 | Adaptivity | 3 | 3 | Search with keyboard open at 2.0x and landscape still untested |
| **Total** | | **17/20** | **17/20** | **Good** |

Counts now: **0 P0, 0 P1, 0 P2, 6 P3** (the 5 original P3s plus N1). The score does not move because every dimension's remaining gap is the same one as in SF-P2: nothing here was exercised on a device. A TalkBack, landscape, 2.0x and Android 14 back-gesture pass, and a keyboard-open search test at 2.0x, would justify 18.

### Recommended Actions
1. Run one emulator pass (TalkBack, landscape, 2.0x, search with the keyboard open, Android 14 back gesture), then re-run `/impeccable audit`.
2. **[P3] `/impeccable harden`**: add a Copy semantics action to `SfInfoRow`; show "Clear filters" only when filters exist.
3. **[P3] `/impeccable polish`**: keep results visible during refresh; wire `image_url` into the cards with `cacheWidth`. End with `/impeccable polish`.
