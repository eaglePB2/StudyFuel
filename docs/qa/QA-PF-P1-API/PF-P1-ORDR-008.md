---
issue_id: "PF-P1-ORDR-008"
name: Handover rules
type: Verification
status: Closed
module: "ORDR"
---
### Handover works by token or code with normalisation, shop-scoped lookup, identical 404s and a locked already_collected check.
> [!check]  Detailed Verification
> - **Test Case:** HandoverTest.php: token from paid, preparing, ready; code exact, lowercase, no prefix, padded; skipped steps share the collected time; already_collected 422 body is exactly message, code, order (equal to show output) and collected_at is unchanged; second handover refused; unknown, other-shop token and code, wrong token and never-paid give byte-identical 404; 12 bad-body cases give field 422 without a code key; 31st call is 429.
> - **Result:** HandoverRequest.php:12-27 normalises, then validates with required_without and prohibits; the controller (lines 56-69) looks up inside the shop scope and runs the already_collected guard inside the lock via HttpResponseException; AppServiceProvider.php:45 sets 30/min. All pass.
> - **Conclusion:** Matches POST /partner/handover.
