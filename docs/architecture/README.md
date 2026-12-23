# Architecture

Studyfuel is a university food pre-order system: students order ahead and collect without queueing, campus stalls prepare and hand over orders, and admins run the platform. It is one Flutter app (student and partner roles), a Laravel API with a Filament admin panel, PostgreSQL and a queue worker, all in Docker Compose.

This page is the index of the diagram set. Each diagram is an SVG that renders on GitHub, with its editable HTML source in [`src/`](src/). Every box, arrow, table, status and route was taken from the code or config, and the "Derived from" note under each diagram names the files. Where a diagram shows less than the code has, the "Left out" note says what and why.

**Reading order for a first look:** system context, containers, order lifecycle, checkout sequence.

| Brand | Meaning |
|---|---|
| StudyFuel (SF) | student role in the app |
| PartnerFuel (PF) | partner (stall) role in the same app |
| AdminFuel (AF) | admin panel at `/admin` (Filament) |

For contrast: the 2023-24 diploma version documented data-flow diagrams and an ERD but had no use-case diagrams; this rebuild adds C4, use-case, state and sequence views, all checked against the code.

## Context and structure (C4)

### System context (C4 level 1)

![System context (C4 level 1)](01-system-context.svg)

Shows who uses Studyfuel and what it depends on. Students, partner stalls and admins (with a super admin who manages other admins) use one system, which calls Stripe or PayPal for payments and an SMTP server for email. It frames the project before any technical detail.

<sub>**Derived from:** backend/app/Enums/Role.php, backend/app/Policies/AdminPolicy.php:52, backend/app/Providers/PaymentServiceProvider.php, backend/config/services.php, backend/.env.example (PAYMENT_DRIVER, MAIL_*), backend/app/Payments/*, backend/routes/web.php (webhooks/stripe)<br>**Left out:** PayPal return pages, the Flutter payment web view, dev-only routes. Which provider is live is a config choice, noted in the diagram footer.</sub>

### Containers (C4 level 2)

![Containers (C4 level 2)](02-containers.svg)

The runtime pieces: the Flutter app, one Laravel process that serves both the JSON API and the Filament admin panel at /admin, a queue worker, PostgreSQL, SMTP mail and the payment providers. Queue, cache and sessions all use the database driver, so no Redis is needed. The worker sends the queued mail.

<sub>**Derived from:** backend/composer.json, app/pubspec.yaml, docker-compose.yml, backend/Dockerfile:1,24, backend/.env.example (QUEUE_CONNECTION, CACHE_STORE, SESSION_DRIVER=database, MAIL_HOST=mailpit), backend/config/queue.php:16, backend/app/Providers/Filament/AdminPanelProvider.php:44-47, backend/app/Notifications/*<br>**Left out:** Adminer, the one-shot composer service (see 09), filesystem image storage, the Flutter WebView to the provider page, Filament refunds calling the gateway (see 03c). Production mail transport is unknown (open question).</sub>

### API components: request path (C4 level 3)

![API components: request path (C4 level 3)](03a-api-components.svg)

Five route groups, each with its middleware (auth:sanctum, active, verified, student, merchant, throttle) and controllers, feeding the services they actually import. The money path (checkout, capture) is highlighted. Authorisation is done server-side by middleware, not by the app.

<sub>**Derived from:** backend/routes/api.php, backend/routes/web.php, backend/bootstrap/app.php:24-30, backend/app/Http/Middleware/*, controller `use` lines under backend/app/Http/Controllers, backend/app/Services/*<br>**Left out:** /dev routes (local only), individual endpoints, rate limiter names, models other than the group. There is no app/Jobs and routes/console.php only has `inspire`: the only queued work is the four ShouldQueue notifications. No scheduler entries exist. Node count (11) is over the usual 9 because five route groups are the content; arrows are all straight.</sub>

### API components: payments (C4 level 3)

![API components: payments (C4 level 3)](03b-api-payments.svg)

The PaymentGateway interface has three drivers (Fake, Stripe, PayPal). PaymentServiceProvider reads PAYMENT_DRIVER and binds exactly one; unknown values, or fake outside local/testing, are refused. This keeps tests free of network calls and secrets.

<sub>**Derived from:** backend/app/Payments/PaymentGateway.php, backend/app/Providers/PaymentServiceProvider.php, backend/config/services.php, backend/app/Payments/{Fake,Stripe,PayPal}Gateway.php, backend/app/Http/Controllers/Checkout/OrderController.php:35,130, backend/app/Services/Admin/Refunds.php:20<br>**Left out:** StripeGateway is also bound on its own for the webhook controller (see blurb in 02 sources), result/value classes (GatewayOrder, CaptureResult, RefundResult), PaymentUrls.</sub>

### Admin panel components (C4 level 3)

![Admin panel components (C4 level 3)](03c-admin-components.svg)

The Filament panel at /admin only admits active, verified admins. Resources check policies (super admin only for managing admins, any admin for the rest) and call admin services, which write the audit log, queue invite and refund emails and issue refunds through the payment gateway.

<sub>**Derived from:** backend/app/Providers/Filament/AdminPanelProvider.php, backend/app/Models/User.php:35, backend/app/Providers/AppServiceProvider.php:49-58, backend/app/Policies/*, backend/app/Services/Admin/*, backend/app/Filament/*, backend/app/Notifications/*<br>**Left out:** widget classes, individual resources' pages, FAQ editing details.</sub>

## Data

### Data model 1 of 3: accounts and catalogue

![Data model 1 of 3: accounts and catalogue](04a-erd-accounts-catalogue.svg)

Shows who can sign in and what the stalls sell. One `users` table holds students, merchants and admins, told apart by a `role` column. A merchant account owns exactly one shop, a shop has opening hours and foods, and foods carry tags through a join table. Dashed boxes mark tables drawn in the other two diagrams, with the foreign keys that point back here.

<sub>**Derived from:** backend/database/migrations/0001_01_01_000000_create_users_table.php, 2026_11_28_072734_create_personal_access_tokens_table.php, 2026_11_28_100000_add_role_to_users_table.php, 2026_11_28_110000_add_phone_and_deactivated_at_to_users_table.php, 2026_11_28_110100_create_email_codes_table.php, 2026_11_29_100000_create_merchants_table.php, 2026_11_29_100100_create_merchant_hours_table.php, 2026_11_29_100200_create_foods_table.php, 2026_11_29_100300_create_tags_tables.php, 2026_12_02_100000_add_avatar_path_to_users_table.php, 2026_12_02_110000_add_deleted_at_to_foods_table.php, 2026_12_03_100000_add_pause_to_merchants_table.php, 2026_12_04_100000_add_is_super_admin_to_users_table.php, 2026_12_07_100000_add_catalogue_moderation_columns.php, 2026_12_13_100000_add_pickup_slots.php; backend/app/Models/User.php, Merchant.php, MerchantHour.php, Food.php (SoftDeletes, line 18), Tag.php, Models/Accounts/RoleUser.php.<br>**Left out:** Key columns only; full column lists live in the migrations (for example users.name, phone, avatar_path, password; merchants.description, address, image_path). Tables drawn vs. migrations: this diagram draws 8 tables (users, personal_access_tokens, email_codes, merchants, merchant_hours, foods, tags, food_tag). Together with 04b (4) and 04c (3) that is 15 project tables. The migrations create 22 tables in total; the other 7 are Laravel framework tables, listed in a note box and not drawn: password_reset_tokens, sessions, cache, cache_locks, jobs, job_batches, failed_jobs. The Accounts models (Student, Partner, Admin) are role-filtered views of `users`, not separate tables. There is no EmailCode model; the table is used through User.</sub>

### Data model 2 of 3: orders, payments and ratings

![Data model 2 of 3: orders, payments and ratings](04b-erd-orders-payments.svg)

Shows what is stored when a student orders food. An order belongs to one student and one stall, holds copies of the food names and prices at order time, and has a payment record. A student can rate each ordered item once. Totals are kept as whole sen (MYR cents), and the pickup token and pickup slot live on the order.

<sub>**Derived from:** backend/database/migrations/2026_11_30_100000_create_orders_tables.php, 2026_12_01_100000_add_order_pickup_and_food_ratings.php, 2026_12_03_110000_add_merchant_paid_at_index_to_orders_table.php, 2026_12_07_100000_add_catalogue_moderation_columns.php, 2026_12_09_100000_add_order_refunds.php, 2026_12_10_100000_add_dashboard_order_indexes.php, 2026_12_13_100000_add_pickup_slots.php, 2026_12_15_100000_add_stripe_payment_driver.php; backend/app/Models/Order.php (relations lines 136-156), OrderItem.php, Payment.php, FoodRating.php; backend/app/Enums/OrderStatus.php, PaymentStatus.php.<br>**Left out:** Key columns only; full column lists live in the migrations. 4 tables drawn (orders, order_items, payments, food_ratings); users, merchants and foods appear only as dashed stubs that point to diagram 04a. Indexes and CHECK constraints are not drawn. The order status list (9 values) is shown in diagram 06.</sub>

### Data model 3 of 3: admin audit log and FAQ

![Data model 3 of 3: admin audit log and FAQ](04c-erd-admin-faq.svg)

Shows the two admin-side tables. Every admin action is written to an append-only audit log that records who did it, what changed and which row it touched. The FAQ shown in the app is stored as categories and entries that admins can edit.

<sub>**Derived from:** backend/database/migrations/2026_12_04_100100_create_admin_audit_logs_table.php, 2026_12_07_100100_create_faq_tables.php; backend/app/Models/AdminAuditLog.php, FaqCategory.php, FaqEntry.php; backend/app/Services/Admin/Audit.php (the one writer), Moderation.php, Refunds.php, Tags.php, Accounts.php, Faq.php (audited subject types).<br>**Left out:** Key columns only; full column lists live in the migrations. 3 tables drawn. The audit log's `subject_type` / `subject_id` is a polymorphic reference with no database foreign key, drawn as a dashed line to a note listing the subject types found in the code (users, merchants, foods, food_ratings, orders, tags, FAQ rows). The seeded FAQ text is not shown.</sub>

### Order lifecycle

![Order lifecycle](06-order-state.svg)

Shows the nine statuses an order can have and who moves it between them. A student creates and pays the order, the stall prepares it and hands it over, and an admin can refund a paid order. Unpaid orders expire on their own. A table under the diagram lists the actor and the checks for each move, with the source line.

<sub>**Derived from:** backend/app/Enums/OrderStatus.php (cases, chain, canAdvanceTo, isRefundable), backend/app/Models/Order.php:85 (advanceTo), :104 (expireIfDue), backend/app/Services/OrderCapture.php:45,57,96, backend/app/Http/Controllers/Checkout/OrderController.php:64-84,140-146, backend/app/Http/Controllers/Partner/PartnerOrderController.php:40-76, backend/app/Services/Admin/Refunds.php:28-75, backend/app/Http/Controllers/Payments/StripeWebhookController.php:28-60, backend/routes/api.php:56-65, backend/routes/web.php:20-36, backend/app/Enums/PaymentStatus.php, backend/database/migrations/2026_11_30_100000_create_orders_tables.php, 2026_12_01_100000_add_order_pickup_and_food_ratings.php, 2026_12_09_100000_add_order_refunds.php.<br>**Left out:** Dev-only moves are not drawn: the `orders:dev-advance` command, `POST dev/orders/{code}/advance` and the dev demo-order endpoint, which are routed only in the local and testing environments (AppServiceProvider.php:102-105). Seed and demo commands (DemoRefundedOrder, DemoFootage) that write statuses directly are also left out. Four paid-or-later statuses share one arrow to Refunded, drawn from the group box. The payments.status path (created, captured, refunded; 'failed' is in the enum but no code sets it) is a footnote, not a second diagram. An already-charged Stripe order that dies (expired, cancelled, failed) keeps its order status; only the payment becomes refunded (OrderCapture.php refundIfPaid).</sub>

## Who does what

### Use cases: student (StudyFuel)

![Use cases: student (StudyFuel)](05a-usecase-student.svg)

Everything a student can do in the app, grouped into account, browsing, ordering and profile. Dashed arrows mark the three optional steps (choosing a pickup slot, cancelling an unpaid order, rating a collected food). It shows the product scope at a glance without reading the code.

<sub>**Derived from:** backend/routes/api.php (lines 30-65, 99-106), backend/app/Http/Controllers/Checkout/OrderController.php, backend/app/Http/Controllers/Orders/RatingController.php:34, backend/app/Services/PickupSlots.php, app/lib/features/{auth,browse,cart,checkout,orders,profile}, app/lib/features/checkout/providers/payment_notifier.dart (cancel on cancel_url), app/lib/features/checkout/checkout_body.dart:167 (ASAP / Pick a time)<br>**Left out:** order stats on the profile header (GET /v1/me/stats), theme/appearance sheet (local only), resend-code detail of email verification; they sit inside the ovals shown. Ovals are in one column on purpose (straight actor lines, no crossings), so this exceeds the usual 9-node budget; arrows stay at 1 per oval.</sub>

### Use cases: partner (PartnerFuel)

![Use cases: partner (PartnerFuel)](05b-usecase-partner.svg)

What a stall (partner) can do: work the order queue, hand orders over by QR scan or typed code, keep the menu and store up to date, and read sales and reviews. Two dashed arrows show optional extras (new-order alert on the active list, CSV export on the sales dashboard).

<sub>**Derived from:** backend/routes/api.php (lines 67-97, middleware `merchant`), backend/app/Http/Controllers/Partner/*, app/lib/features/{merchant_orders,merchant_menu,merchant_store,merchant_sales,profile}, app/lib/features/merchant_orders/new_order_alert.dart, app/lib/features/merchant_sales/widgets/export_action.dart<br>**Left out:** tag lookup (GET /v1/partner/tags, part of the food form), per-route detail. Partners are created by an admin, so there is no self-registration use case.</sub>

### Use cases: admin and super admin (AdminFuel)

![Use cases: admin and super admin (AdminFuel)](05c-usecase-admin.svg)

The Filament admin panel use cases. A super admin is drawn as a specialisation of admin (hollow-triangle arrow): it inherits everything an admin does and alone manages admin accounts and exports the admin list. Refund is an optional step on an order's detail page.

<sub>**Derived from:** backend/app/Policies/AdminPolicy.php (every method checks `is_super_admin`), AdminAuditLogPolicy.php, CataloguePolicy.php, FaqPolicy.php, PartnerPolicy.php, StudentPolicy.php, backend/app/Filament/Resources/*, backend/app/Filament/Pages/{Dashboard,Auth/Login}.php, backend/app/Filament/Widgets/*, backend/app/Filament/Support/{AccountActions,ModerationActions,FaqActions}.php, backend/app/Services/Admin/*, backend/app/Models/User.php:35<br>**Left out:** the audit entry every action writes (a side effect, not an actor goal); invite, reset and deactivate sub-actions are folded into "Manage partners / admin accounts". Admins cannot delete accounts, shops, foods, ratings, orders or audit entries (those policies return false; foods and ratings are hidden, not deleted). FAQ entries (`FaqPolicy::delete`, `FaqActions.php:30`) and tags (`TagResource.php:67`, `Tags.php`) are the only things they can delete; both are shown in the diagram.</sub>

### Flow: student ordering

![Flow: student ordering](08a-flow-student-order.svg)

End-to-end student order across student, app, API, payment provider and stall. The cart lives on the phone only; the server prices it, offers ASAP or 15-minute slots, creates the order, and marks it paid after the provider confirms. The stall cooks, the student shows a QR or code, the stall hands over, and only then can the student rate.

<sub>**Derived from:** app/lib/features/cart/cart_notifier.dart:16-18, backend/routes/api.php:45-65, backend/app/Http/Controllers/Checkout/OrderController.php (store, capture), backend/app/Services/OrderCapture.php, backend/app/Services/PickupSlots.php (STEP 15), backend/app/Payments/{PayPalGateway,StripeGateway,FakeGateway}.php, backend/app/Providers/PaymentServiceProvider.php, app/lib/features/checkout/{checkout_body.dart,providers/payment_notifier.dart}, app/lib/features/orders/{orders_polling,order_pickup_panel,order_item_rating_line}.dart, backend/app/Http/Controllers/Orders/RatingController.php:34<br>**Left out:** failure paths (expired, out of stock, slot taken), the API-to-provider calls (create and capture are shown as one hand-off each), the demo `fake` payment driver used locally. 12 steps over 5 lanes (above the 9-node default; lane count is within the swimlane limit).</sub>

### Flow: partner order queue

![Flow: partner order queue](08b-flow-partner-queue.svg)

How a paid order moves through a stall: it appears with a banner, sound and vibration, staff tap Start preparing then Mark ready, the student shows a QR or typed code, and the stall scans or types it to hand over. The status only moves forward: paid, preparing, ready, collected.

<sub>**Derived from:** backend/app/Http/Controllers/Partner/PartnerOrderController.php (advance, handover), backend/app/Enums/OrderStatus.php, backend/app/Models/Order.php:85 (advanceTo, forward only), app/lib/features/merchant_orders/{merchant_orders_screen,new_order_alert,new_order_banner}.dart, app/lib/features/merchant_orders/scanner/*, app/lib/features/orders/orders_polling.dart:7 (15 s)<br>**Left out:** advance is allowed to skip `preparing` (paid straight to ready), `already_collected` and `invalid_transition` errors, order history, refunds (admin only).</sub>

## Behaviour over time

### Checkout: price the cart, create the order, open the payment page

![Checkout: price the cart, create the order, open the payment page](07a-seq-checkout.svg)

Shows what happens when a student taps Pay. The server, not the app, computes the total from current menu prices, saves a pending order, asks the payment provider to create its own order and hands back a payment URL for the app to open. It matters because no price or payment secret ever comes from the phone.

<sub>**Derived from:** backend/routes/api.php:59-62, backend/app/Http/Controllers/Checkout/OrderController.php:35-110, backend/app/Services/CheckoutQuoter.php:24-45, backend/app/Payments/PaymentGateway.php, backend/app/Payments/PaymentUrls.php, backend/app/Providers/PaymentServiceProvider.php:21-35, app/lib/features/checkout/providers/payment_notifier.dart, app/lib/features/checkout/payment_web_view_page.dart<br>**Left out:** POST /v1/checkout/quote (same pricing code, writes nothing; mentioned in the footnote), the below-minimum-amount and pickup-slot checks, the 502 gateway failure rollback, the fake/demo driver (local/testing only, same flow), the /payments/return page (the app intercepts the URL and never loads it, payment_notifier.dart:54-66).</sub>

### Capture: the app's return call and the Stripe webhook share one path

![Capture: the app's return call and the Stripe webhook share one path](07a-seq-capture.svg)

After the student pays, the order is only marked paid once the server has asked the provider and re-checked stock and pickup slot. The app's call and the Stripe webhook both run the same OrderCapture code, so a double notification never produces a double payment. The pickup token is issued at this moment.

<sub>**Derived from:** backend/routes/api.php:61 (POST /v1/orders/{id}/capture), backend/app/Services/OrderCapture.php:27-100 (capture), backend/app/Http/Controllers/Checkout/OrderController.php:130-135, backend/routes/web.php:21, backend/app/Http/Controllers/Payments/StripeWebhookController.php:28-62<br>**Left out:** payment_declined, order_expired, out_of_stock and slot_unavailable answers; webhook signature check (shown in 07a-seq-late-refund); the controller hop (OrderController::capture just calls OrderCapture).</sub>

### Late payment: money for a dead order is refunded automatically

![Late payment: money for a dead order is refunded automatically](07a-seq-late-refund.svg)

If a student's Stripe payment lands after the order has expired, been cancelled or failed, the server asks Stripe whether the session was paid and, if so, refunds it in full. The order keeps its terminal status; the payment row records the refund. This protects students from being charged for food they cannot collect.

<sub>**Derived from:** backend/app/Services/OrderCapture.php:64-66, :115-151 (refundIfPaid), backend/app/Http/Controllers/Payments/StripeWebhookController.php:28-62, backend/app/Payments/StripeGateway.php:55-118, backend/app/Payments/PaymentGateway.php (paysBeforeCapture), backend/app/Enums/ApiError.php:28<br>**Left out:** gateway reply arrows (budget); the 503 retry when the refund fails and the admin-refund case are in the footnote/not drawn; PayPal and fake drivers (paysBeforeCapture is false, so this path does not run).</sub>

### Pickup handover: QR scan or typed code

![Pickup handover: QR scan or typed code](07b-seq-handover.svg)

The student shows a QR code (payload `studyfuel:pickup:{token}`) with the order code under it; the stall scans it or types the code. The partner API looks the order up only among that shop's orders and moves it to `collected`. The student app then sees the new status and can rate each item.

<sub>**Derived from:** app/lib/features/orders/order_pickup_panel.dart:19-44, app/lib/features/merchant_orders/scanner/{merchant_scan_screen,handover_submit,pickup_code}.dart, app/lib/features/merchant_orders/data/partner_orders_repository.dart:77-93, backend/routes/api.php:68-72, backend/app/Http/Controllers/Partner/PartnerOrderController.php:57-75, backend/app/Http/Requests/Partner/HandoverRequest.php, backend/app/Models/Order.php:42-98, backend/app/Http/Controllers/Orders/RatingController.php:34, app/lib/features/orders/orders_polling.dart (15 s detail poll)<br>**Left out:** not_found (other shop's or unpaid order), invalid_transition, camera-permission fallback, the preparing/ready steps (PartnerOrderController::advance).</sub>

### Sign-up: register, email code, verify

![Sign-up: register, email code, verify](07c-seq-auth.svg)

A student registers with a university email (domain checked against config), gets a Sanctum token and a 6-digit code by email, and must enter the code before they can order. The code is stored hashed, expires after 15 minutes and allows 5 wrong tries per client IP. Mail is queued so registering returns quickly.

<sub>**Derived from:** backend/routes/api.php:32-41, backend/app/Http/Controllers/Auth/AuthController.php:25-42,75-81, backend/app/Http/Controllers/Auth/EmailVerificationController.php:17-30, backend/app/Services/EmailCodes.php:26-82, backend/app/Http/Requests/Auth/RegisterRequest.php:40-47, backend/config/studyfuel.php:10-13, backend/app/Notifications/EmailCodeNotification.php, backend/app/Models/User.php:23-32, backend/.env.example:37,49-52, docker-compose.yml (queue and mailpit services)<br>**Left out:** forgot/reset password (same EmailCodes service; skipped for the lifeline budget), resend endpoint, throttles, error branches.</sub>

### Sign-in: token issue and the verified-email gate

![Sign-in: token issue and the verified-email gate](07c-seq-login.svg)

Login checks the password and issues a Sanctum token that the app stores in the device keystore. Every later request passes auth, active-account and verified-email middleware; an unverified account gets a 403 `email_unverified` instead of data. Role checks (student, merchant) happen on the server the same way.

<sub>**Derived from:** backend/routes/api.php:33,37-39,46-47, backend/app/Http/Controllers/Auth/AuthController.php:44-81, backend/app/Http/Middleware/EnsureEmailIsVerified.php, backend/app/Http/Middleware/EnsureAccountActive.php, backend/bootstrap/app.php:28-30, backend/config/sanctum.php:53, backend/database/migrations/2026_11_28_072734_create_personal_access_tokens_table.php, backend/app/Enums/ApiError.php:39, app/lib/core/api/token_store.dart<br>**Left out:** wrong-password / deactivated error answers, throttling, logout, the student/merchant role middleware. MerchantController stands in for any verified-only browse endpoint.</sub>

## Running it

### Local deployment

![Local deployment](09-deployment.svg)

The Docker Compose stack `studyfuel` (app, queue worker, PostgreSQL 18, Mailpit, Adminer, plus a one-shot composer installer), all ports bound to 127.0.0.1. The Android emulator reaches the API at 10.0.2.2:8000, the emulator's alias for the host. Two more projects reuse the same file with an override: `it1` for integration tests and `rec1` for demo footage, both on the fake payment driver.

<sub>**Derived from:** docker-compose.yml, tools/integration/compose.it.yml, tools/integration/run.mjs:15-18, tools/demo-footage/compose.rec.yml, tools/demo-footage/record.mjs:17-21, app/lib/core/config/app_config.dart:1-5<br>**Left out:** volumes of it1/rec1, env values other than the payment driver, healthchecks except db. Over the deployment type's budget (nodes) on purpose; it1/rec1 are one box each. No production deployment is documented in the repo, so none is drawn.</sub>

## Notes for readers and maintainers

- **Conventions.** C4 diagrams use person / system / container / component boxes labelled with technology; the skill has no named C4 type, so they are built from its architecture layouts. The ERDs show key columns only (full lists live in `backend/database/migrations`); together the three ERDs draw all 15 project tables, and the 7 Laravel framework tables are listed in a note, not drawn. The use-case diagrams are built from ellipses and actor boxes, again without a dedicated skill type.
- **Larger than the skill's default node budget** on purpose: `03a`, `05a`-`05c`, `08a` and `09`. The content is a list (route groups, use cases, steps), and splitting it would only add noise.
- **Regenerating.** Edit `src/<name>.html`, then export with the `diagram-design` skill: `python scripts/export_svg.py src/<name>.html <name>.svg --system-fonts`. System fonts keep the SVGs free of network requests. No PNG copies are shipped (the PNG exporter needs a browser driver that is not installed here).
- **Facts that differ from older prose.** `CLAUDE.md` describes payments as PayPal sandbox; the code has three drivers (`paypal`, `stripe`, `fake`) selected by `PAYMENT_DRIVER`, and the diagrams show that. Order expiry is lazy (no scheduler exists). `payments.status` has a `failed` value that no code sets.
- **Open points.** The production mail provider and any production deployment are not described in the repo, so they are not drawn.
