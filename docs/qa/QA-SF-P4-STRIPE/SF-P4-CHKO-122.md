---
issue_id: "SF-P4-CHKO-122"
name: Webhook security
type: Verification
status: Closed
module: "CHKO"
---
### Signature, empty secret, staleness, CSRF exclusion and throttle on POST /webhooks/stripe.
> [!check]  Detailed Verification
> - **Test Case:** StripeGatewayTest.php webhook group: wrong secret, unsigned, 1 hour old and empty configured secret all answer 400 and pay nothing; unknown session and other event types answer 200; unverifiable session answers 503; route metadata contains throttle:120,1 and excludes the web group (routes/web.php:19-20). Note: Laravel disables CSRF while testing, so the POST tests alone prove nothing about CSRF; the route-metadata assertion is the real evidence.
> - **Result:** Blank STRIPE_WEBHOOK_SECRET is refused before constructEvent (StripeWebhookController.php:28-31). The event only nudges: payment is re-verified through the Stripe API.
> - **Conclusion:** Meets the brief.
