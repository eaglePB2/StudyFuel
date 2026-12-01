---
issue_id: "SF-P5-ORDR-108"
name: Clearing a comment omits the field
type: Wishlist
status: Open
severity: Low
module: "ORDR"
---
### Removing a comment sends no comment key instead of null.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Contract robustness
> - **Observation:** orders_repository.dart:50 uses 'comment': ?comment, so an empty comment is omitted. orders-v1.md says PUT replaces and empty becomes null, so it works only if the server replaces fully.
> - **Root Cause:** Null-aware element drops the key.
> - **Impact:** If the backend ever merges instead of replaces, a cleared comment would stay.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Send 'comment': comment (explicit null) and agree it in the contract.


> [!check] 2026-12-01 Re-Audit (delta: impeccable P2 fixes + advanceOrder)
> - **Status:** Still open
> - **Resolution:** Still open. Not touched by the uncommitted delta (a11y wording, SfButton semantics, spokenCode, advance_order helper); behaviour unchanged.
> - **Sign-off:** 
