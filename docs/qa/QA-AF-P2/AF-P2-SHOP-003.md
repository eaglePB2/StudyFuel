---
issue_id: "AF-P2-SHOP-003"
name: Deactivation overwrites admin hide reason
type: Wishlist
status: Open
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
