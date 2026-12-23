---
issue_id: "SF-P1-CORE-162"
name: "Queue worker never resolves gateway"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Queue worker never resolves gateway.

**Test case:** Checked 146: where the payment gateway is resolved, and what the queue service runs.

**Result:** No PaymentGateway, StripeGateway or PayPalGateway reference under backend/app/Notifications; backend/app/Jobs, Listeners and Mail do not exist. The four ShouldQueue classes are CatalogueModerated, EmailCodeNotification, InviteNotification and OrderRefunded (mail only). docker-compose.yml:33-35: `queue` runs `queue:work --tries=3 --sleep=1`. So "restart `app` only" in docs/api/checkout-v1.md:122 and docs/payments/stripe.md:13 is correct.

**Conclusion:** Pass.
