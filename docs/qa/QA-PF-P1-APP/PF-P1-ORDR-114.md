---
issue_id: "PF-P1-ORDR-114"
name: Sound asset, secrets, legacy
type: Verification
status: Closed
module: "ORDR"
---
### Asset originality, licence note, secrets and legacy/ copying.
> [!check]  Detailed Verification
> - **Test Case:** Read tool/generate_alert_sound.dart and assets/sounds/README.md; grepped merchant_orders, components and tests for legacy and credentials.
> - **Result:** The WAV is synthesised from sine waves by the committed script (no samples); the README states original work, CC0. No keys, tokens or passwords in the diff (the integration test uses the seed account from backend/README.md:45). No legacy/ imports or copied code.
> - **Conclusion:** Clean.
