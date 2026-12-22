---
issue_id: "SF-P1-CORE-104"
name: "No fake or PayPal on S04 and S16"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# No visible text on the checkout and admin refund screens still says fake or PayPal.

**Test case:** Grep (case-insensitive) `fake|paypal` over `app/lib`, `backend/resources`, `backend/app`; read the order infolist, refund notification path and payment page.

**Result:** `app/lib` and `backend/resources` hold no user-visible match (only code comments). In `backend/app` the matches are class names, the `fake` driver key, the `/dev/fake-paypal/` route path, comments and the real PayPalGateway. The admin Driver entry maps `fake` to "Demo" (`OrderResource.php:153`), ids are `DEMO-`, `DEMO-CAP-`, `DEMO-REF-`, and the refund error is "Demo refund failure.". The app's web view shows no URL. The caller reports a frame contact sheet of S16 with no such text; S04 was not run on an emulator.

**Conclusion:** Pass.
