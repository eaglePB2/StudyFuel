---
issue_id: "PF-P3-STOR-001"
name: Empty minutes pauses indefinitely
type: Wishlist
status: Closed
severity: Medium
module: "STOR"
---
### POST /partner/store/pause with minutes "" returns 200 and pauses until reopened, but the contract says 422 for any value other than 15, 30, 60 or null.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract deviation (Should-fix, non-blocking)
> - **Observation:** Probe (scratch Pest file outside the repo, run in the one-off container): POST {"minutes":""} returned 200 with pause {paused: true, paused_until: null}. StorePauseRequest.php:13 uses present, nullable, integer:strict, in:15,30,60.
> - **Root Cause:** Laravel's ConvertEmptyStringsToNull middleware turns "" into null before validation, so it is read as 'until I reopen'. The strings '30' and 'x' are correctly rejected (StoreTest.php:319).
> - **Impact:** Only a malformed client can send it (the app sends null). Effect: the stall stops taking orders with no end time until it resumes, instead of getting a 422.
> - **Action Items:**
>   - [ ] `Backend`: In StorePauseRequest::rules or prepareForValidation, reject a minutes key whose raw input ($this->getContent / json()) is an empty string, and add a case with [['minutes' => '']] to StoreTest.php:319.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 60c625c. `backend/bootstrap/app.php:25` skips empty-string-to-null for api/v1/partner/store/pause only; `StorePauseRequest.php:20-23` refuses ""; null still valid. Proof: `Partner/StoreTest.php` pause cases.
> - **Sign-off:** 
