---
issue_id: "SF-P4-CHKO-169"
name: "Closures of 154-157 are true; tests and docs match"
type: "Verification"
status: "Closed"
module: "CHKO"
github_issue: "None"
---
# The resolutions of SF-P4-CHKO-154 to 157 match the code, the new tests pin the behaviour, and the docs describe it.

**Test case:** Checked each closing note against the code; vendor ManagesAttributes.php:88 (`$expiresAt = 1440`) and :186 (`withoutOverlapping($expiresAt = 1440, ...)`), Laravel v13.48.0; Event.php:254-262 releases the mutex in `finally`; `node tools/docs/check-citations.mjs`: OK, 202 citations.

**Result:** 154: both parts true (already-refunded recorded; rotation). 155: header, full batch, empty secret and stale-id tests exist and the note admits the real multi-process race is not tested (it is a sequential stand-in). 156: counts `Refused` and thrown errors, exit 1 (stricter than the original ask). 157: `withoutOverlapping(10)` and `(5)` asserted via `expiresAt`. Mutation reasoning: dropping the `Idempotency-Key` header fails the header assertion; an empty secret that still called Stripe fails `calls` unchanged; batch rotation mutation fails per the session. Docs stripe.md match, apart from the exception report noted in SF-P4-CHKO-163.

**Conclusion:** Verified; the four closures stand. Full-suite result is the session's to append.
