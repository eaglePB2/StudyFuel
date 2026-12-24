Title: [SF-P1-CORE] Docs wishlist follow-ups: driver wording, footage caption, citation script reach

Medium · CORE

### Description

Open wording and tooling follow-ups from the docs wishlist round of 2026-12-23.

### Expected behavior

* Docs name every accepted payment driver and agree with CLAUDE.md.
* The footage caption states 21 to 28 days.
* The citation script covers the architecture footers or is documented as README-only.

### Actual behavior

* checkout-v1.md:122 says only `paypal`; CLAUDE.md:20 says "Stripe only" though PayPal still exists. (Correction 2026-12-24, SF-P1-CORE-166: superseded; CLAUDE.md:20 now says Stripe in use, PayPal sandbox driver kept.)
* README.md:14 says 28 days for all stalls; the script reads one file.

### Suggested Action Items

- [ ] SF-P1-CORE-153: add `stripe` to the driver sentence in docs/api/checkout-v1.md:122.
- [ ] SF-P1-CORE-154: `Decision`: wording for the PayPal driver in CLAUDE.md.
- [ ] SF-P1-CORE-155: reword the README caption (21 to 28 days).
- [ ] SF-P1-CORE-156 (closed): `Decision` still open: CI or pre-commit.
- [x] SF-P1-CORE-165 (closed in 661b144): make the short-form pattern in check-citations.mjs:19 accept lowercase directories or report unclaimed `.php::` cites.

### Screenshots

None.

### References

- Report items: [SF-P1-CORE-153](SF-P1-CORE-153.md), [SF-P1-CORE-154](SF-P1-CORE-154.md), [SF-P1-CORE-155](SF-P1-CORE-155.md), [SF-P1-CORE-156](SF-P1-CORE-156.md)
- Found in: audit of 2026-12-23, by reading code and running the script.
