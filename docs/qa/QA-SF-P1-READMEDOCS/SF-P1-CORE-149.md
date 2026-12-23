---
issue_id: "SF-P1-CORE-149"
name: "docs/api changes match the code"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# 35 changed statements in docs/api/*.md match the routes, requests, resources and services; SF-P4-CHKO-141 acceptance met.

**Test case:** Read `git diff docs/api` (10 files) and checked each changed statement against backend/routes/api.php, RegisterRequest, UserResource, OrderResource, ReviewController and ReviewResource, CheckoutQuoter, CartRequest, OrderController, MerchantBrowse, Merchant, Food, FoodIndexRequest, PartnerOrderController, PartnerOrderResource, Order::estimatedReadyAt, OrderStatus, AppServiceProvider throttles, routes/web.php (media), the add_order_refunds migration, app/lib merchant_shell.dart, checkout_messages.dart and checkout_body.dart.

**Result:** All match, among them: `avatar_url` field and `url()` source; register email trim/lower/max 255 and phone required; `verified` on browse, checkout and partner groups and not on auth or profile; paused shop makes `is_open_now` false; `admin_hidden_at` in visibility; `is_paused`/`paused_until`; reviews endpoint (10 per page, updated_at then id desc, shortened reviewer); `payments` columns and `refunded`; blocking order closed, paused, closing_soon; `pickup_at`, items 1-20 distinct; Quote `slots`; Order fields; `/media` dirs foods and merchants; `q` max 100 and unknown filter 422; refunded order is 404 for advance; store image DELETE unthrottled and POST 20/min; five shell tabs; `GET /v1/faq` with a phone cache; admin refund and AF-P3. SF-P4-CHKO-141: the app shows `belowMinimum(minimum_sen)` and a Back to cart button when `minimumSen != null`; the doc now says so (checkout-v1.md:167, :176).

**Conclusion:** Pass. One doc inconsistency logged as SF-P1-CORE-146.
