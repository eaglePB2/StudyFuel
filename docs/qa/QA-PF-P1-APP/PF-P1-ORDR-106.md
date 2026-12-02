---
issue_id: "PF-P1-ORDR-106"
name: Invalid token retry loops
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### A 422 field-validation answer shows Retry, which resubmits the same bad code instead of moving on.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** UX
> - **Observation:** handover_result_sheet.dart:76-85 maps every HandoverFailed to Retry, and merchant_scan_screen.dart:117-119 resubmits the same arguments; partner_orders_messages.dart:25 says 'That code is not valid'. Typed input is pre-checked by normalizeTypedCode, so only a malformed QR token can reach this.
> - **Root Cause:** One failure sheet for all non-404 errors.
> - **Impact:** A QR with the studyfuel:pickup: prefix and a garbage token shows a Retry that can never succeed.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: For ApiValidationException make the primary action Scan next instead of Retry.
