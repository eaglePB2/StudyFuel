---
issue_id: "AF-P1-CORE-014"
name: Grey-400 on light surfaces, axe gaps
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### Other Filament uses of grey-400 on light (and grey-500 on dark) are under 4.5:1 and the spec does not scan every state in dark mode; the '-' placeholder could also say 'Never'.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility coverage / copy
> - **Observation:** (a) Filament uses `text-gray-400` in light mode for input placeholders, sort and search icons, empty-state icon (#a1a1a1 on white 2.58:1; icons need 3:1 under WCAG 1.4.11). axe does not test `::placeholder` or SVG icons, so the spec cannot catch it. Shared UI kit (Filament), listed for awareness. (b) Dark mode is scanned only for the four list pages (af-p1-accounts.spec.ts:445); login, invite, partner-create and the deactivate modal are light only. (c) `label-content-name-mismatch` is disabled for the four list pages with a written reason (spec lines 146-157): narrow and acceptable. (d) The '-' accessible name on link cells (AdminResource.php:56,59) is acceptable but terse; 'Never' for Last active and 'No' for Super admin would read better to screen-reader users.
> - **Root Cause:** Default Filament shade usage; scan scope.
> - **Impact:** Low; polish.
> - **Action Items:**
>   - [ ] `Backend`: Use clearer placeholder text ('Never', 'No') on those two columns.
>   - [ ] `Frontend`: Add dark-mode scans for partner-create and the modal; consider a 3:1 check for icons.
