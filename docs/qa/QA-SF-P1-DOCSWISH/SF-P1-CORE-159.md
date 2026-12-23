---
issue_id: "SF-P1-CORE-159"
name: "Stripe wording and Facts bullet true"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Stripe wording and Facts bullet true.

**Test case:** Checked 125: diploma sentence, CLAUDE.md Payment line, P4 and AF-P3 rows, and the new bullet in docs/architecture/README.md.

**Result:** grep "diploma" under docs/architecture: no hits. CLAUDE.md:20, :44, :94 now say Stripe; the legacy module table (`payment/paypal`) is untouched. The bullet is right: three drivers in PaymentServiceProvider.php:25-31, `services.payment_driver` = `env('PAYMENT_DRIVER')` with no default (config/services.php:32), unknown value refused (:40), fake only in local and testing, `.env.example:65` sets `fake`, lazy expiry (Order.php:104), `failed` never set.

**Conclusion:** Pass. Wording risk logged as SF-P1-CORE-154.
