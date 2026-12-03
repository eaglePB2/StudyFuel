---
issue_id: "QA-PF-P4-102"
name: Exported CSV left in temp dir
type: Wishlist
status: Open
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
