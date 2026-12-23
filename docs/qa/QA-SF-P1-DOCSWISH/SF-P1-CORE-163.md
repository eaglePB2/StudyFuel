---
issue_id: "SF-P1-CORE-163"
name: "Backend README and partner text true"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Backend README and partner text true.

**Test case:** Checked backend/README.md and docs/api/partner-store-v1.md:42.

**Result:** The extension list `pdo_pgsql pcntl gd exif intl zip` equals backend/Dockerfile:9. QA folders exist for SF-P1 to SF-P7, PF-P1 to PF-P4 and AF-P1 to AF-P4, matching the new phases sentence. Partner text: Accounts::deactivate (:139-161) sets `unlisted_reason = DEACTIVATED_REASON` (:24, :157) only when the shop is still active (a shop an admin already hid keeps its reason, :155-156); tokens deleted (:149); reactivate (:164-176) does not touch the shop; `account_deactivated` is 403 (ApiError.php:13, :39); StoreResource.php:30 builds `admin_hidden` from `unlisted_reason`. The queue sentence lists the four notification types.

**Conclusion:** Pass.
