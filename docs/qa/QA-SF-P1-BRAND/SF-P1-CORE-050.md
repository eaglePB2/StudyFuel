---
issue_id: "SF-P1-CORE-050"
name: README file list and sizes drift
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### brand/README.md does not match the files in brand/svg.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Docs accuracy
> - **Observation:** The README says icons and lines are 6-15 KB, but `partnerfuel-mark-icon.svg` is 5.8 KB and `studyfuel-wordmark-icon.svg` is 23 KB. `studyfuel-wordmark-icon.svg` is not in the file table at all. `tools/brand_trace.py:362-372` writes the SVGs but not `compare.png`, and the README does not say how compare.png is made.
> - **Root Cause:** Sizes written by hand before the last regeneration (files dated 00:06-00:17).
> - **Impact:** A reader cannot tell what `studyfuel-wordmark-icon.svg` is for or how to rebuild compare.png.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: `brand/README.md:20-22`: add the missing file, drop the size ranges (point to `ls -l`) and say how compare.png is produced.
