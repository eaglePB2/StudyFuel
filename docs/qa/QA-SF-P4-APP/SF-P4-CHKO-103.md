---
issue_id: "SF-P4-CHKO-103"
name: Return URL prefix match too loose
type: Wishlist
status: Open
severity: Medium
module: "CHKO"
---
### The return_url and cancel_url are matched with a bare startsWith, so an empty URL matches every page and a shorter id would match a longer one.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Security hardening / test quality
> - **Observation:** payment_notifier.dart:50 and :54 use url.startsWith(returnUrl) / startsWith(cancelUrl) with no boundary. PaymentSession.fromJson (order.dart) accepts an empty string, and ''.startsWith matches everything, including the first approve_url load, so an empty return_url would trigger capture at once. A return_url ending in order=50 also matches order=501. Hostnames cannot be spoofed because the stored URL includes scheme, host and path, and the server re-checks the payment on capture, so no money is at risk. The contract itself says 'starting with'. payment_flow_test.dart:210-226 ends with expect(notifier, isNotNull), which asserts nothing, and no test uses a lookalike URL.
> - **Root Cause:** Prefix match is the contract wording implemented literally; no input checks on the server-provided URLs.
> - **Impact:** Low risk today (server is trusted, capture is server verified), but a server bug or an open redirect inside the PayPal page could trigger capture or cancel at the wrong time.
> - **Action Items:**
>   - [ ] `Backend`: None
>   - [ ] `Frontend`: Reject empty return/cancel URLs in PaymentSession.fromJson; match on scheme, host, port and path equality plus the query prefix up to the next '&'; add tests for a lookalike host and for order=5 vs order=501; drop the vacuous isNotNull assertion.
