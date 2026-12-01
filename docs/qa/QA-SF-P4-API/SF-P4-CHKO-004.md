---
issue_id: "SF-P4-CHKO-004"
name: Return URLs come from the Host header
type: Wishlist
status: Open
severity: Low
module: "CHKO"
---
### return_url, cancel_url and the fake approve_url are built from the request Host, with no trusted-host list and no configured base URL for non-local use (author note 3).
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Security hardening
> - **Observation:** backend/app/Payments/PaymentUrls.php:13-18 and FakeGateway.php:22 use url(), which trusts the Host header; bootstrap/app.php has no trustHosts or trustProxies. The only caller whose Host matters is the one creating their own order, so an attacker can redirect only their own PayPal return (no cross-user effect, unlike emailed reset links). Residual risks: a shared cache or proxy that forwards an arbitrary Host could poison a response; behind a TLS-terminating proxy without trustProxies the URLs come out as http://, which PayPal live may refuse or the app prefix match may miss.
> - **Root Cause:** Request-host URLs exist so the Android emulator (10.0.2.2) works.
> - **Impact:** Low in dev; Low-Medium in production.
> - **Action Items:**
>   - [ ] `Backend`: Outside local/testing build the URLs from config('app.url') (https) and add trustHosts/trustProxies for the deployment; keep request-host behaviour for local/testing only.
>   - [ ] `Frontend`: None (the app never builds these URLs)
