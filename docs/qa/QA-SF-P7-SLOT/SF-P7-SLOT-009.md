---
issue_id: "SF-P7-SLOT-009"
name: pickup_at accepts loose date strings
type: Wishlist
status: Open
severity: Low
module: "SLOT"
---
### `pickup_at` uses the `date` rule, which allows relative words and offset-less values parsed as UTC.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Validation
> - **Observation:** CartRequest.php:15 `nullable|date`; OrderController.php:66 `CarbonImmutable::parse`. Such values simply miss the grid and give slot_unavailable (no safety issue, security review agrees), but the contract says ISO 8601 and malformed = field error.
> - **Root Cause:** Permissive rule.
> - **Impact:** Wrong error code for `tomorrow` / `12:30`.
> - **Action Items:**
>   - [ ] `Backend`: Use `date_format` ISO 8601 with offset.
>   - [ ] `Frontend`: None
