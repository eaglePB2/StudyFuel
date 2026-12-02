# PF-P2 Menu: shape brief (impeccable shape, Operate mode)

Screen spec is `docs/api/partner-menu-v1.md` "App notes". This brief adds the design decisions. Assumptions are marked; discovery questions were answered by the contract and PRODUCT.md (no human was available to ask).

## Job and audience
A stall owner at the counter, between orders, one hand busy, phone in glare. Mode: **Operate**. Success: find a food in under 3 seconds, flip it off or fix its stock in one or two taps, add a new food in under a minute.

## Direction
- Existing world only: `Sf*` tokens, Inter, green fill with dark text, red reserved for errors. No new colour. PartnerFuel red/purple never as UI accent.
- Thesis: the list is a **control panel**, not a catalogue. Every row answers "is this sellable right now?" at a glance: stock line and switch carry the state, the photo is secondary.
- State language (never colour alone; each has text or icon):
  - On, stock above 5: neutral "12 left".
  - Low (1..5): "3 left" plus a **Low** badge (warning tone, icon + text).
  - Sold out (0): "Sold out" in error-tone text with icon; the row stays on the menu list but the name/price dim only if the switch is off.
  - Off menu: switch off and an "Off menu" text badge; row content dimmed to ~60% but still legible (contrast stays AA).
- Focal moment: the low-stock banner above the list ("N foods low on stock", tap selects that filter). One banner, not per row noise.

## Menu tab layout (top to bottom)
1. AppBar "Menu".
2. `SfSearchBar` (hint "Search your menu"), debounced ~300 ms, server `q`.
3. Filter chips in a horizontally scrolling row: All, On menu, Off menu, Low stock, each with its count from `meta.counts` (e.g. "Low stock 4"). `SfChip`, 48 dp tall hit area.
4. Low-stock banner (`SfInlineBanner`, warning variant) when `counts.low_stock > 0` and the filter is not already Low stock.
5. List, pull-to-refresh. Row = image thumbnail 56 dp (placeholder icon when null), name (1 line, ellipsis), price (`SfPrice`), stock line and badge, trailing switch inside a 48x48 target, overflow `⋮` (Quick stock, Edit). Row height at least 72 dp. Tap = Edit, long-press = Quick stock.
6. FAB "Add food" (extended, icon + label) bottom-end, clear of the bottom nav and the list's last row (list bottom padding).
- Offline banner pattern from `paged_notifier`/orders screen: if a refresh fails while rows are shown, "Offline, retrying" info banner, rows stay.
- States: loading (skeleton rows), empty-all ("No food yet", message, Add food button), empty-filtered ("Nothing matches" with clear-filter action), error with retry.
- Switch is optimistic: flip immediately, PATCH `{is_active}`, roll back and show a snackbar with the mapped message on error. Counts update locally at once, then reconcile with the server list. Disable the switch for that row while its request is in flight.

## Add/Edit form (full screen route, not a sheet)
- AppBar: title "Add food" / "Edit food", Back; Save in a sticky `SfBottomActionBar` (not only in the app bar), disabled while saving, label "Save".
- Order of fields (thumb-reach friendly, most-edited first): photo, name, price, stock, "Show on menu" switch, tags, description. (Assumption: description is last because it is rarely edited at the counter.)
- Photo: **square** preview (server crops to 1:1), tap opens the shared photo sheet (gallery, camera, remove). Text hint "Square photos work best".
- Price: `SfTextField` with "RM" prefix, decimal keyboard, accepts `8`, `8.5`, `8.50`; parsed to integer sen by string/integer maths, never `double` in the request. Range RM 0.10 to RM 1000.00.
- Stock: `SfQuantityStepper` (min 0, max 9999) plus a typeable value; semantics "Stock, 12".
- Tags: selected tags as removable chips (counter "2 of 5"); a text input under them; suggestions from `/partner/tags?q=` as tappable chips with their food count; typed text with no exact match shows "Create 'xyz'". At 5 tags the input is disabled with helper "Up to 5 tags". 422 `tags.N` shown on the chip N (error border + message under the chip row).
- "Show on menu" switch row (default on), helper text "Off keeps it as a draft".
- Edit only: destructive **Delete food** text button at the very bottom, away from Save, opens a confirm dialog naming the food ("Delete 'Nasi Lemak Ayam'? Past orders keep it. This can't be undone.").
- Validation inline on blur and on Save; first invalid field gets focus; 422 field errors under their fields.
- Save flow: create or patch, then upload the picked image (new food: right after the create returns an id). If the image upload fails after a successful save, keep the food, show "Saved, but the photo could not be uploaded" and stay on the form in edit mode for that id so Retry works.
- Unsaved changes: back asks to discard only when the form is dirty.

## Quick-stock sheet
Bottom sheet: food name, large `SfQuantityStepper` (min 0 max 9999) with typeable value, quick chips "Sold out (0)" and "+10", one primary "Update stock". PATCH `{stock}`; closes and updates the row on success; error inline in the sheet.

## Accessibility and ranges
- 48 dp targets everywhere, text scale to 200% without clipping (rows grow, switch and `⋮` stay put; chips scroll), dark mode through tokens.
- Semantics: row = one node "Nasi Lemak Ayam, RM 8.50, 3 left, low stock, on the menu" with the switch as a separate labelled `toggled` node and `⋮` labelled "More actions for Nasi Lemak Ayam"; stepper labelled with the food.
- Ranges: 0 to 500 foods (server cap), names 2 to 80 chars (ellipsis in rows), price RM 0.10 to 1000.00.

## Reuse and boundaries
- Make the avatar photo sheet **shared** (one generic photo-actions sheet taking callbacks and a "has photo" flag); `AvatarSheet` becomes a thin user of it.
- New `Sf*` components only if reused; one widget per file, `const` constructors, each in Widgetbook. Candidates: `SfStockLine` (stock text + Low/Sold-out badge) and `SfTagChipInput`. Row and form pieces used once stay in the feature folder.
- Untouched: shell, router refresh rule (refresh only on redirect inputs), Orders and Profile code beyond the shared sheet.
- Anti-goals: no swipe-to-delete (PRODUCT.md mentions it for the old app; the contract uses a confirm dialog), no polling, no categories/options, no per-stall threshold.
