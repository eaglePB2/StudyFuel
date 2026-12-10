---
issue_id: "AF-P1-STUD-006"
name: Phone numbers exported with a leading quote
type: Wishlist
status: Closed
severity: Low
module: "STUD"
---
### Every student phone starting with + is exported as '+60..., which shows the quote in spreadsheets.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** `Csv::cell` (backend/app/Support/Csv.php:14-16) prefixes `+` as the spec requires; student phones are stored as +60... so the Phone column always shows a leading apostrophe.
> - **Root Cause:** Spec rule applies to all columns.
> - **Impact:** Admins must strip the quote before using the numbers.
> - **Action Items:**
>   - [ ] `Backend`: Optional: keep the rule but export phones as text-safe digits (country code without +), or note it in the spec.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed (evidence only). `backend/app/Support/Csv.php:11-14`: a phone like `+60 12-345 6789` matches the digits-only regex and is left alone; other `+`/`=`/`-`/`@` cells keep the quote prefix.
> - **Sign-off:** 
