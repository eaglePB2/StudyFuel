CLOSED in re-audit 2026-12-23: do not post this draft.

Title: [SF-P1-CORE-121] Derived-from cites lines past file end

Medium · CORE

### Description

Eight `file:line` citations in `docs/architecture/README.md` (07a-capture, 07a-late-refund, 07c-auth) point past the end of the file they name, for example `OrderCapture.php:186-259` in a 166-line file. Three more are off by one or name the wrong folder.

### Expected behavior

* Every `file:line` in the README exists and shows what the diagram claims.
* Every path in a "Derived from" note resolves.

### Actual behavior

* Over end of file: `OrderCapture.php:186-259,223-225,261-310`, `StripeWebhookController.php:410-444,410-468`, `EmailVerificationController.php:99-112`, `EmailCodes.php:143-206`, `RegisterRequest.php:46-53`.
* `api.php:62` is cancel (capture is `:61`); `api.php:60-63` misses `POST /orders` (`:59`); `checkout/payment_notifier.dart` lives in `checkout/providers/`.

### Potential Impact

* The "checked against code" claim cannot be reproduced for three diagrams.

### Suggested Action Items

- [ ] `Docs`: replace each with the real line or the method name.
- [ ] `Docs`: fix the three near-misses.

### Screenshots

None. Not a visual finding.

### References

- Report item: [SF-P1-CORE-121](SF-P1-CORE-121.md)
- Found in: audit of 2026-12-23, by script (citation vs file length) and reading.
