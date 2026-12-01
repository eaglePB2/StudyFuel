---
issue_id: "SF-P5-ORDR-107"
name: Timeline current step not announced
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### Screen readers hear times but not which step is current.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Accessibility
> - **Observation:** order_status_timeline.dart:52 MergeSemantics reads label plus time or 'Not yet'. The current step is only bold (line 72) and the check icon has no label. The status badge does announce through a live region (order_details_body.dart:87).
> - **Root Cause:** Visual-only emphasis.
> - **Impact:** Minor: the status is announced elsewhere on the page.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Add Semantics(selected: s == status) or append 'current' to the merged label.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. The delta does not touch the timeline widget; the current step is still not announced.
> - **Sign-off:** 
