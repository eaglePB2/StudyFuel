---
issue_id: "SF-P2-AUTH-112"
name: Timers, disposal and double submit
type: Verification
status: Closed
module: "AUTH"
---
### Timers are cancelled, async setState is guarded and double submits are blocked.
> [!check]  Detailed Verification
> - **Test Case:** Read all auth screens: dispose, mounted guards, loading guards, countdown timer.
> - **Result:** Verify timer cancelled in dispose and on restart (verify_email_screen.dart:46,56); AuthField and controllers disposed everywhere; every setState after await is mounted-guarded; submit methods return early while in flight; tests named loading blocks a second submit exist.
> - **Conclusion:** No leak or stale setState found.
