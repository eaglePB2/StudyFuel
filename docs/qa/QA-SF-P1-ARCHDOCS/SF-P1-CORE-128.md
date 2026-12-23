---
issue_id: "SF-P1-CORE-128"
name: "Sequences match routes and code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The six sequence diagrams (07a x3, 07b, 07c x2) use the real routes, methods, calls, codes and limits.

**Test case:** Compared 07a-checkout, 07a-capture, 07a-late-refund, 07b-handover, 07c-auth and 07c-login with `routes/api.php`, `web.php`, `OrderController`, `OrderCapture`, `StripeWebhookController`, `StripeGateway`, `PartnerOrderController`, `HandoverRequest`, `RatingController`, `AuthController`, `EmailCodes`, `ApiError`, `sanctum.php`.

**Result:** Routes and verbs match (`POST /v1/orders`, `/{id}/capture`, `POST /webhooks/stripe`, `POST /v1/partner/handover`, `GET /v1/orders/{id}`, `PUT /v1/order-items/{id}/rating`, register, `email/verify`, login). Order of calls is right: quote, cancel old pending, save, gateway createOrder; capture locks, rechecks slot and stock, then gateway capture, then paid with pickup token; webhook runs the same OrderCapture; late payment asks Stripe read-only, refunds, order keeps status; 503 on failed refund. 6-digit code, hashed, 15 minutes, 5 wrong tries per IP, 30-day token (43200 min), 403 `email_unverified`, 422 `already_collected`, 422 `order_not_collected`, QR payload `studyfuel:pickup:{token}`, token shown only while active, typed code SF- plus 6 characters. Arrow directions are correct (app calls API; webhook calls OrderCapture; OrderCapture calls gateway).

**Conclusion:** Pass for content. Only the source line numbers under these diagrams are wrong, see SF-P1-CORE-121.
