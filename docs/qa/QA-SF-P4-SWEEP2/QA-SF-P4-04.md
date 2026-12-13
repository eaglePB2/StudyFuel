---
issue_id: "QA-SF-P4-04"
name: StoreTest needs MenuImageTest constant
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### `StoreTest` "it is served at /media/merchants and other dirs stay 404" fails when the file is run alone: `Undefined constant "MEDIA_NAME"`.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test isolation (pre-existing, not from this diff)
> - **Observation:** `backend/tests/Feature/Partner/StoreTest.php:269-272` uses `MEDIA_NAME`, defined only in `backend/tests/Feature/Partner/MenuImageTest.php:7`. Targeted run of 6 files here: 203 passed, 1 failed (this test). Passes in the full serial run because Pest loads MenuImageTest first.
> - **Root Cause:** Global `const` shared between test files.
> - **Impact:** A targeted run of StoreTest looks red; no production effect.
> - **Action Items:**
>   - [ ] `Backend`: Define the constant in StoreTest too (or in `tests/Pest.php`).
>   - [ ] `Frontend`: None
