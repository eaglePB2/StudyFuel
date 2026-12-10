---
issue_id: "AF-P2-SHOP-003"
name: Deactivation overwrites admin hide reason
type: Wishlist
status: Closed
severity: Medium
module: "SHOP"
---
### Deactivating a partner whose shop an admin already hid replaces the admin's reason with 'Partner account deactivated'.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Data integrity / UX
> - **Observation:** Accounts.php:156-158 always sets `unlisted_reason` to DEACTIVATED_REASON and logs `is_active: [true,false]` even when the shop was already unlisted. After reactivation the Shops table shows 'Hidden by admin' with the wrong reason, the partner's store banner shows the wrong reason, and the first admin's reason lives only in the audit log. Moderation::guard refuses to hide an already-unlisted shop for exactly this reason (Moderation.php:93), but the reverse order is not guarded.
> - **Root Cause:** Deactivate does not check the shop's current state.
> - **Impact:** An admin's moderation decision and its reason are lost silently; List again can then re-list a shop an admin meant to keep hidden.
> - **Action Items:**
>   - [ ] `Backend`: Only set the deactivation reason (and write the 'shop.unlisted' audit) when the shop is currently listed; add a Pest test for hide then deactivate then reactivate.
>   - [ ] `Frontend`: None
> [!check] 2026-12-10 Re-Audit 
> - **Status:** Fixed
> - **Resolution:** Fixed by 8d4b777. `backend/app/Services/Admin/Accounts.php:155-159` only unlists and sets the deactivation reason when the shop is still active, so an admin's reason is kept and no `shop.unlisted` audit row is written; reactivation leaves the shop hidden. Proof: `Admin/PartnerTest.php::keeps an admin hide reason through deactivation and reactivation, and List again still works` (fails before: reason became 'Partner account deactivated'). Edge noted, not a bug: Moderation::restore can relist a shop whose partner is still deactivated (same as before the fix).
> - **Sign-off:** 
