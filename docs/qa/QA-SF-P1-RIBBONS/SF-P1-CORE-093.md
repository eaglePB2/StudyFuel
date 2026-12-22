---
issue_id: "SF-P1-CORE-093"
name: "Stale studyfuel-mark copy in backend"
type: "Wishlist"
status: "Open"
severity: "Low"
module: "CORE"
github_issue: "None"
---
# backend/public/brand/studyfuel-mark.svg differs from brand/svg/studyfuel-mark.svg and nothing refreshes it.

## Summary

### Description

`backend/public/brand/studyfuel-mark.svg` (used as favicon and logo in `backend/resources/views/invite/layout.blade.php:8,30`) is an older trace than `brand/svg/studyfuel-mark.svg` (8 lines differ). `copies()` in `tools/brand_finish.py` only copies the AdminFuel files to `backend/public/brand/`. Not caused by this change.

### Expected behavior

* The backend copy equals the source, or the README says it is a separate file.

### Actual behavior

* The two files differ and the README says only AdminFuel files go to the backend.

### Suggested Action Items

- [ ] `Decision`: refresh the copy and add it to `copies()`, or leave it.

## Detail

**Issue classification:** Wishlist, Low. Pre-existing; found while comparing copies.

**Root cause:** `tools/brand_finish.py` `copies()` does not list `studyfuel-mark.svg` for the backend.

**Evidence:** `git diff --no-index backend/public/brand/studyfuel-mark.svg brand/svg/studyfuel-mark.svg` shows 8 insertions, 10 deletions. None as a screenshot.

**Not checked:** how different the two look when rendered.

## History

None yet.
