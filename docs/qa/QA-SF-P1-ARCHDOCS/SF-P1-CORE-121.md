---
issue_id: "SF-P1-CORE-121"
name: "Derived-from cites lines past file end"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# Eight "Derived from" source citations in `docs/architecture/README.md` point past the end of the file they name, and three more point at the wrong line or folder.

## Summary

### Description

The README says every diagram's "Derived from" note names the code it came from. For 07a-capture, 07a-late-refund and 07c-auth, eight `file:line` citations are beyond the last line of the real file (for example `OrderCapture.php:186-259`, a 166-line file). Three more are off: `api.php:62` is the cancel route, and one file path has the wrong folder.

### Expected behavior

* Every `file:line` in the README exists and shows the thing the diagram claims.
* Every path in a "Derived from" note resolves.

### Actual behavior

* `OrderCapture.php:186-259`, `:223-225`, `:261-310` (file has 166 lines); `StripeWebhookController.php:410-444`, `:410-468` (87 lines); `EmailVerificationController.php:99-112` (42 lines); `EmailCodes.php:143-206` (83 lines); `RegisterRequest.php:46-53` (48 lines).
* 07a-capture cites `routes/api.php:62` for capture; capture is `:61` (`:62` is cancel). 07a-checkout cites `api.php:60-63`; `POST /v1/orders` is `:59`.
* 08a cites `app/lib/features/checkout/payment_notifier.dart`; the file is `checkout/providers/payment_notifier.dart`.

### Potential Impact

* A maintainer who follows a citation to check a diagram lands on nothing, so the "verified against code" claim cannot be reproduced for those three diagrams.

### Suggested Action Items

- [ ] `Docs`: replace each wrong citation with the real line or, better, the method name (`OrderCapture::capture`, `refundIfPaid`, `EmailCodes::send/consume`, `RegisterRequest::universityEmail`).
- [ ] `Docs`: fix `api.php:62` to `:61`, `api.php:60-63` to `:59-62`, and the `payment_notifier.dart` path.

### Screenshots

None. Not a visual finding.

## Detail

**Issue classification:** Bug, Medium. The diagram contents I checked for these three diagrams are correct; the provenance notes are wrong, which breaks the PO's rule that sources are stated and checkable.

**Root cause:** Line numbers were written for a longer version of these files, or copied between notes. Nothing checks them.

**Evidence:**

- Script run 2026-12-23 in the worktree: for every `path:N[-M]` in README.md and the SVG text, resolve the path and compare with the line count. Result: 8 citations over end of file (list above), all others in range. Real positions: `OrderCapture::capture` starts near line 26 and `refundIfPaid` is at `OrderCapture.php:115-151`; `StripeWebhookController::__invoke` is `:28-62`; `EmailCodes::send` `:26-40`, `consume` `:47-82`; `EmailVerificationController::verify` `:17-30`; `RegisterRequest::universityEmail` `:40-47`.
- `backend/routes/api.php:59-62` read directly.

**Not checked:** Whether the other 60 or so in-range line citations land on exactly the intended statement; about 35 were spot-read and matched.

## History

**Re-audit 2026-12-23 (HEAD f08101f plus uncommitted working-tree changes):** Closed. The eight past-EOF citations are fixed in docs/architecture/README.md: OrderCapture.php:27-100 and :64-66, :115-151 (capture and refundIfPaid, file is 166 lines), StripeWebhookController.php:28-62, EmailVerificationController.php:17-30 (42 lines), EmailCodes.php:26-82 (83), RegisterRequest.php:40-47 (48). Near-misses fixed: api.php:61 for capture, api.php:59-62 for checkout, path checkout/providers/payment_notifier.dart. A script re-checked all 82 path:line citations in README, src/*.html and the SVGs: every file resolves and every range is within the file; I read the cited lines for each changed range and all support the claim (list in report section 6).

**Closed 2026-12-23:** fixed by the code-worker on the working tree (docs only); the PO decides the commit. Pull request: none yet (uncommitted). Checked by: citation script plus reading every changed range against the code. Not tested: None
