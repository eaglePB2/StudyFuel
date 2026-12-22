---
issue_id: "SF-P1-CORE-105"
name: "Demo card page escaping is safe"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The new payment page cannot inject markup.

**Test case:** Read `PaymentPageController::demoCard` and `page()`.

**Result:** The route id is limited to `DEMO-[A-Z0-9]{12}` and then looked up in the database; the approve and cancel URLs go through `e()`; the title and CSS are constants. Tags balance (`<p><strong>..</strong></p><p>..</p><p><a>..</a></p>`). Approve and cancel behaviour (redirects, payload flag) is unchanged.

**Conclusion:** Pass.
