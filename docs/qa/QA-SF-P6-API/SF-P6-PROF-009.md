---
issue_id: "SF-P6-PROF-009"
name: ext-exif not declared in composer
type: Wishlist
status: Closed
severity: Low
module: "PROF"
---
### The code now needs the exif PHP extension but composer.json does not require it.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Refactoring / deploy safety
> - **Observation:** AvatarController.php:80 calls `exif_read_data()`. Only backend/Dockerfile:8 installs the extension; backend/composer.json has no `ext-exif` (or `ext-gd`) entry.
> - **Root Cause:** The dependency lives only in the Docker image.
> - **Impact:** Low: an image or host built without exif returns a 500 (undefined function) on every avatar upload instead of failing at `composer install`.
> - **Action Items:**
>   - [ ] `Backend`: Add `"ext-exif": "*"` (and `"ext-gd": "*"`) to composer.json `require`.
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 44cf385. `backend/composer.json:10` requires `ext-exif`; `backend/Dockerfile:8` installs exif and ImageService uses exif_read_data. Config-only (composer metadata), so no test; composer.lock platform entry updated in the same commit.
> - **Sign-off:** 
