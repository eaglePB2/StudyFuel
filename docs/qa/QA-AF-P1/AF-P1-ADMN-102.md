---
issue_id: "AF-P1-ADMN-102"
name: Invites
type: Verification
status: Closed
module: "ADMN"
---
### Invite lifecycle matches the spec: 72h expiry, single use, resend kills the old link, one generic message, not interchangeable with the mobile reset flow.
> [!check]  Detailed Verification
> - **Test Case:** InviteTest (13 cases) including 71h/73h boundaries, unknown email vs bad token identical body, deactivated account, 10/min throttle, mobile reset code vs invite token both ways. Code read: broker 'invites' expire 4320 (config/auth.php), token deleted on use.
> - **Result:** All pass.
> - **Conclusion:** Invite spec met. The mobile flow uses email_codes, the default broker is unused.
