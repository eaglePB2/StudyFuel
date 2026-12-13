---
issue_id: "PF-P3-STOR-114"
name: StoreTest depends on constant in another file
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### Running StoreTest.php alone fails with an undefined constant MEDIA_NAME.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test isolation smell (found 2026-12-13, sweep 3 audit)
> - **Observation:** tests/Feature/Partner/StoreTest.php:269-272 uses `MEDIA_NAME`, which is defined only in tests/Feature/Partner/MenuImageTest.php:7. A targeted run of StoreTest alone fails on the undefined constant; the full suite passes because Pest loads MenuImageTest first. Confirmed by grep: no other definition exists.
> - **Root Cause:** A `const` declared at the top of one test file is used by another; it works only when both files are loaded.
> - **Impact:** Developers and QA running one file get a misleading failure; a rename or reordering of files could break the full run.
> - **Action Items:**
>   - [ ] `Backend`: Move `MEDIA_NAME` to tests/Pest.php (or define it locally in StoreTest.php).
>   - [ ] `Frontend`: None
