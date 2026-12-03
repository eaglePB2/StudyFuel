---
issue_id: "QA-PF-P4-DASH-102"
name: Exported CSV left in temp dir
type: Wishlist
status: Closed
severity: Low
module: "DASH"
---
### The shared CSV stays in the cache folder after sharing.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Privacy hygiene, Low
> - **Observation:** SystemCsvSharer writes customer names and orders to the temp directory (app/lib/features/merchant_sales/providers/csv_sharer.dart:24-30) and never deletes it. The name is server-controlled but sanitised (partner_sales_repository.dart:92-98), so it cannot escape the folder.
> - **Root Cause:** No cleanup after SharePlus.share returns.
> - **Impact:** Sales rows with customer names remain in the app cache until the OS clears it. Not readable by other apps on Android.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Delete the file in a finally after share(), or clean old studyfuel-sales-* files before writing.


> [!check] 2026-12-03 Re-Audit
> - **Status:** Fixed
> - **Resolution:** csv_sharer.dart:36-48 writes into `<temp>/studyfuel-sales-exports`, deletes only that folder before each export (recursive delete scoped to `folderName`, line 38), and deletes the file in `finally` (line 45-47). Path traversal: the filename is sanitised to `[A-Za-z0-9._-]` with all-dots names falling back (partner_sales_repository.dart:92-98), so it cannot leave the folder. Tests csv_sharer_test.dart:26-46 check the sweep, that unrelated temp files survive, deletion after share, and deletion when the share sheet throws. Accepted caveat: leftovers from a killed run are swept only on the next export.
> - **Sign-off:**
