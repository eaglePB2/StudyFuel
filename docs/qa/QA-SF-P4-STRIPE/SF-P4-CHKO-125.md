---
issue_id: "SF-P4-CHKO-125"
name: Refund, secrets, migration, tests
type: Verification
status: Closed
module: "CHKO"
---
### Stripe refund idempotency key refund-{code}, no secret in app/ or stored payload, migration up and down, no-network tests.
> [!check]  Detailed Verification
> - **Test Case:** StripeGatewayTest.php refund group: key header asserted, succeeded stored as COMPLETED, pending as PENDING, failure leaves order paid and shows only the generic provider message, exception text carries no sk_ key. grep for sk_/whsec_ literals in backend/app, config, routes, database, docs and app/lib finds none. Stored payload keeps only id, status, payment_status, intent, amount, currency (no url). Migration 2026_12_15_100000 drops and re-adds payments_driver_check; down fails loudly when stripe rows exist and Postgres DDL is transactional. Tests use StripeHttpFake with ApiRequestor::setHttpClient, reset in afterEach: no network. Other test changes (stripe to braintree as the unknown driver, new wording in RefundTest, OrdersScreenTest, e2e) match the production strings.
> - **Result:** Sound.
> - **Conclusion:** Meets the brief.
