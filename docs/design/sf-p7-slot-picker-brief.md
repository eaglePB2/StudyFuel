# SF-P7 slot picker: design brief (impeccable shape)

Surface: student checkout, "Pickup" section. Mode: **Operate** (a task under time pressure). Source: PRODUCT.md (one-handed, bright sun, hungry to paid in under a minute; every extra tap needs a reason; server is truth; 48dp targets; WCAG 2.2 AA; brand green never as text on light; red only for errors and cancelled).

## Decision
ASAP is preselected and costs zero taps. "Pick a time" is one tap away and reveals the slots **inline in the Pickup section**, not in a modal or a separate page: the student keeps the price, the pay bar and the context in view. No time picker dial (slots are server-made; a free time input would invite invalid times).

## Anatomy
1. **Two-option choice** `ASAP` | `Pick a time` (the existing `SfRangeControl` segmented control, 48dp). ASAP is the initial selection. Under ASAP, one line of text: "Ready about 30 min after payment" (as today, from `prep_minutes`).
2. **Slot grid** (only under "Pick a time"): a wrapping grid of `SfChip` times, 3 per row on a 360dp phone, each at least 48dp tall, label `12:30` (24h as the stall owners read it; no AM/PM). One selected at a time. Nothing is preselected: the pay button stays disabled with the hint "Choose a time" until one is picked (no silent default that the student did not choose).
3. **Full slots** stay in the grid, disabled, with a "Full" caption under the time (not colour alone) and a reduced-contrast treatment that still meets AA for the label; they announce "12:45, full" to screen readers. They are never hidden: the student sees the stall is busy and can choose around it.
4. **No slots** (closed, paused, last slot passed): the "Pick a time" option is disabled with the line "No pickup times left today. Order ASAP or come back tomorrow." (when the stall is closed the existing blocking banner already covers it).
5. **Many slots** (a long day): the grid sits in the page scroll, no inner scroller; the list is today only so at most ~50 chips; group nothing (no hour headings), keep the grid flat.

## Behaviour
- The quote is the source of slots; re-quote on entering checkout and after a `slot_unavailable` answer. The selected slot is remembered while the student toggles ASAP/Pick a time, and cleared if the new quote no longer lists it as available.
- Pay bar: shows the pickup line ("Pickup at 12:30" or "ASAP") above the total so the student confirms what they chose.
- `slot_unavailable` at create or capture: an inline banner at the top of the Pickup section, "That time was just taken. Pick another time.", the grid refreshed from the new quote, ASAP and the cart untouched. For a failed capture order (no charge) go back to checkout with the cart and the banner; copy says "You were not charged."
- Motion: none beyond the platform default for reveal (respect reduce-motion).

## Tokens and components
Existing `SfRangeControl` and `SfChip` plus new **`SfSlotGrid`** (one widget per file in core/components, const constructor, data in: `List<SfSlotOption{label, available}>`, selected index, onSelected). Selected = brand-green fill with dark-on-green text (not green text on light); disabled = surface-variant with "Full". Spacing from `SfSpacing`, radii from `SfRadius`. Add `SfSlotGrid` to Widgetbook (states: none selected, one selected, some full, all full, 12 chips, large text scale).

## Orders surfaces
- Order card and details: "Pickup at 12:30" replaces "Ready around ..." for a slotted order; ASAP unchanged.
- Partner card: a "Pickup 12:30" pill (or "ASAP") in the card's meta row, same weight as the status pill; queue order is the server's.

## Anti-patterns to avoid
Modal bottom sheet for 2 taps of content; a date picker; preselecting the first slot; colour-only "full"; red for full slots (red is for errors); hiding full slots.

Note: the impeccable launcher (`context`) was not run for this small shape pass; the brief is derived from PRODUCT.md and the app component inventory.
