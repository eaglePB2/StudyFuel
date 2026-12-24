---
issue_id: "SF-P1-CORE-198"
name: "Payment, sweep and slot claims match code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The claims in 0005, 0007 and 0008 about gateway, sweep and slots match code and specs.

**Test case:** Read PaymentGateway, PaymentServiceProvider, services.php, .env.example, SweepLatePayments, routes/console.php, docs/payments/stripe.md, checkout-v1.md, pickup-slots-v1.md and the SF-P7 and REFUNDSWEEP reports against 0005, 0007 and 0008.

**Result:** Five interface methods; no default driver and fail-closed fake; PAYMENT_DRIVER=fake in .env.example; BATCH 100, WINDOW_DAYS 3, every five minutes with withoutOverlapping; refund key refund-{code}; PayPal PENDING deferred; slot capacity 10 (1 to 50); ASAP uncapped; lock order user, order, merchant, foods; 422 slot_unavailable; design-brief rejections: all match.

**Conclusion:** Verified, apart from SF-P1-CORE-187 to 190.
