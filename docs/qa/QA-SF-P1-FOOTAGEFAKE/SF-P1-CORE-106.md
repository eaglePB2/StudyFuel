---
issue_id: "SF-P1-CORE-106"
name: "Pay link regex matches only Pay"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The stand-in's regex finds the Pay link and not Cancel or Payment text.

**Test case:** Read `app/integration_test/support/fake_paypal_page.dart:21` against the served markup.

**Result:** `<a[^>]*href="([^"]+)"[^>]*>\s*Pay\b` matches `<a class="btn" href="...">Pay</a>` (the class before href is fine, `&amp;` is undone). `Cancel` does not match, and `\b` rejects words such as `Payment`. The four integration tests use `find.text('Pay')`, an exact match that the checkout button "Pay · RM 6.00" does not satisfy. Not run on an emulator.

**Conclusion:** Pass.
