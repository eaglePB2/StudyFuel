# AF-P3 impeccable audit: AdminFuel Orders

Date 2026-12-09. Scope: Orders list, order view, Refund modal; desktop 1280, light and dark. Evidence: `e2e/admin/screens/af3-{orders-list,order-view,refund-modal}-{light,dark}.png` from the P3 Playwright run, strict axe in light and dark on those three states (clean, no rule disabled), `impeccable detect` on `backend/app/Filament/Resources/Orders` (0 findings), and the source. Operate surface: Filament defaults plus the AF-P1 brand tokens. Read-only: no app code was changed. Not checked: phone width, the failed-refund notification's look, the Refunded order view (its screenshot was not taken).

## Audit Health Score

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Strict axe clean in both themes on all three states. The Filter button's accessible name now carries the active-filter count ("1 active filters"); the Orders table was the first with a default filter and axe had flagged it |
| 2 | Performance | 3 | Eager-loaded student, shop and payment; CSV loads the filtered rows in memory (campus scale) |
| 3 | Theming | 3 | Same tokens as AF-P1/AF-P2; the Refund button red and the modal read well in dark |
| 4 | Responsive | 3 | At 1280px the View action is visible without scrolling (better than the AF-P2 tables). Narrow screens not checked |
| 5 | Implementation integrity | 4 | Detector clean; reuses the shared Filament patterns, one danger action, status shown as text in a badge |
| **Total** | | **16/20** | **Good** |

## Implementation Integrity verdict
Pass. The screens use the existing panel look with no new colours and no decoration. The one custom element is the Refund modal text, which says the amount, the student, what happens to stock, and "This cannot be undone".

## Findings

No P0 or P1 findings.

- **[P2] Long ids break in the middle of a token.** Location: order view, Payment block (`af3-order-view-light.png`): "FAKE-" / "977C9440E67A" and the capture id wrap at the hyphen. A real PayPal id will be longer and harder to copy. Fix: monospace and `break-all` or a copy button. Suggested command: `/impeccable polish`.
- **[P2] The student cell shows only "Student T." in the list.** Correct by the spec's display-name rule, but when two students share a short name the admin cannot tell them apart without opening the order. Fix: show the email as a second line, or a tooltip. Suggested command: `/impeccable clarify`.
- **[P2] Items sit in a bordered card inside a card.** Location: order view, Items section. The nested border adds weight without grouping anything new. Fix: drop the inner border. Suggested command: `/impeccable polish`.
- **[P3] "Paid at" and "Created" repeat the same time on almost every row.** For a paid order they differ by seconds. Fix: hide "Created" by default (toggleable). Suggested command: `/impeccable distill`.
- **[P3] The modal's textarea gives no character count.** The reason is limited to 5–300 characters; the limit only appears as a validation error. Fix: a helper text "5 to 300 characters". Suggested command: `/impeccable clarify`.

## Positive
- The refund modal states the consequence before the form, and the confirm button repeats the amount ("Refund RM 3.50") instead of a generic "Submit".
- Status is always a text badge (Paid, Refunded), never colour alone.
- The default filter "Paid and later" is visible as an active-filters chip with a clear control.
- The timeline shows only steps that happened and names the campus timezone, with no placeholder dashes.
- Light and dark both pass strict axe on the list, view and modal.

## Recommended actions
1. **[P2] `/impeccable polish`**: wrapping of provider ids and the nested Items border.
2. **[P2] `/impeccable clarify`**: email or tooltip on the student cell; character-limit helper text on the reason.
3. **[P3] `/impeccable distill`**: hide "Created" by default.

No P1s. Findings are reported only.
