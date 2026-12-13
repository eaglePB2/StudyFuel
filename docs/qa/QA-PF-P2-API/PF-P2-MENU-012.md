---
issue_id: "PF-P2-MENU-012"
name: NUL byte in name silently truncated
type: Wishlist
status: Closed
severity: Low
module: "MENU"
---
### A name or description containing a NUL byte is accepted (201/200) and stored cut at the NUL, not rejected with 422.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Validation gap (Should-fix, non-blocking)
> - **Observation:** FoodRequest.php:18-19 has no control-character check on name or description (only qRules() has one). Re-audit probe (scratch Pest file outside the repo): POST name="ab\u0000cd", description="x\u0000yz" returns 201 with name hex 6162 ("ab") and description "x". PATCH description="a\u0000b" returns 200. A second POST with the same NUL name returns 422 (duplicate of "ab"). Tags with NUL are 422 via the tag regex. Invalid UTF-8 in a raw JSON body is 422. No 500 was found.
> - **Root Cause:** The PDO Postgres driver drops everything after the NUL; nothing rejects it first.
> - **Impact:** Only a crafted client can send it; the stored text is shortened without telling the user. Not a server error.
> - **Action Items:**
>   - [ ] `Backend`: Reuse the control-character check from FoodIndexRequest::qRules() on name and description (allow newline in description if wanted) and add a test.
>   - [ ] `Frontend`: None

> [!check] 2026-12-13 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** 081bfc6: FoodRequest.php:19-20 applies NoControlCharacters (name strict, description allows tab/newline); ControlCharactersTest.php:9-30; docs/api/partner-menu-v1.md:74-75. Related gap (invalid UTF-8, Unicode controls) logged as SF-P1-CORE-026 and SF-P1-CORE-027. QA report: QA-SF-P1-SWEEP3-P04.
> - **Sign-off:** 
