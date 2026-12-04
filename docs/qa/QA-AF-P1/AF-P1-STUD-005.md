---
issue_id: "AF-P1-STUD-005"
name: CSV export test never checks the file
type: Wishlist
status: Open
severity: Low
module: "STUD"
---
### The panel export test asserts a download and an audit row but not the escaped CSV content.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test gap
> - **Observation:** CsvExportTest.php:31-43 creates a student named '=HYPERLINK("x")' but filters to Deactivated, so that row is not exported; no assertion reads the downloaded body (BOM, quote prefix, filtered rows only). Escaping is only covered at unit level on `Csv`.
> - **Root Cause:** assertFileDownloaded checks only the name.
> - **Impact:** A regression that bypasses `Csv::cell` in the action would pass.
> - **Action Items:**
>   - [ ] `Backend`: Assert the downloaded content (e.g. with assertFileDownloaded content argument) for a filtered export containing a formula-looking name.
>   - [ ] `Frontend`: None
