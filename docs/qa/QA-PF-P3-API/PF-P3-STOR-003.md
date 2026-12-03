---
issue_id: "PF-P3-STOR-003"
name: NUL byte in text silently cut
type: Wishlist
status: Open
severity: Low
module: "STOR"
---
### A NUL byte inside name, description or address is accepted with 200 and stored cut at the NUL.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Validation gap (Should-fix, non-blocking), same class as PF-P2-MENU-012
> - **Observation:** Probe: PATCH name="ab\u0000cd", description="x\u0000y", address="a\u0000b" each returned 200 (no 500). StoreRequest.php:17-23 has no control-character check. Phone and email are protected by their regex and email rules.
> - **Root Cause:** The Postgres PDO driver drops everything after the NUL; nothing rejects it first. The unique-name check also sees the full string, so a NUL name can truncate to a name another stall already has.
> - **Impact:** Only a crafted client can send it; stored text is shortened silently and can bypass the unique-name check. No server error.
> - **Action Items:**
>   - [ ] `Backend`: Reuse the control-character check used for q in FoodIndexRequest::qRules (allow newline in description) on name, description, address, and add a test.
>   - [ ] `Frontend`: None
