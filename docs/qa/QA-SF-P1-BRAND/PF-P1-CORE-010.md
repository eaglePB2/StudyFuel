---
issue_id: "PF-P1-CORE-010"
name: App SVG copies differ from brand/svg
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The app SVGs are not plain copies of the `brand/svg` sources, so two sources of truth exist.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Asset drift risk
> - **Observation:** `app/assets/brand/partnerfuel-wordmark-line.svg` and `studyfuel-wordmark-line.svg` are byte-identical to `brand/svg/`. `partnerfuel-mark.svg` equals `brand/svg/partnerfuel-mark-icon.svg` renamed (title "PartnerFuel mark icon"). `studyfuel-mark.svg` is the hand-drawn mark and differs from both `brand/svg/studyfuel-mark.svg` and `brand/studyfuel-mark-icon.svg`. The two mark files are used only by Widgetbook; the app uses the wordmark lines.
> - **Root Cause:** File names differ between the brand folder and the app.
> - **Impact:** A logo fix in `brand/` is not picked up by the app automatically.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Document the mapping in `app/assets/branding/README.md` or add a copy script/test that compares the files.
