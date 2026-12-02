---
issue_id: "PF-P2-MENU-012"
name: NUL byte in name silently truncated
type: Wishlist
status: Open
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
