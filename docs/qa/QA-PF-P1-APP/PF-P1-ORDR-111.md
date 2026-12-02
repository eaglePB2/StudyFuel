---
issue_id: "PF-P1-ORDR-111"
name: New-order alert diff rules
type: Verification
status: Closed
module: "ORDR"
---
### First load silent, mute, baseline kept across errors, reset on dispose.
> [!check]  Detailed Verification
> - **Test Case:** Read new_order_alert.dart:69-94 and ran new_order_alert_test.dart (first load silent :86, one sound per new id :94, mute :139, error keeps baseline :159, failed first load still first :175, reopen resets :187).
> - **Result:** The listener ignores loading and error states (:77); the baseline is set only from good loads; the provider is autoDispose; mute persists in shared_preferences (:48-64). Handover invalidation does not cause false alerts because the baseline survives.
> - **Conclusion:** Behaves as designed; limitation in ORDR-104.
