# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack
Flutter (one app for every role) + Laravel API + PostgreSQL in Docker. Android first; iOS later only if a Mac running Xcode 26 becomes available. Decided by the user; see `CLAUDE.md`.

## Users
- **Students** at a university campus. They order food between classes and are short on time. They want to skip the queue at campus stalls and pick up without waiting.
- **Merchants**: campus food stall operators. They receive orders, prepare them, mark them ready and hand them over at the counter. They use a phone, or a tablet at the counter during the lunch rush.
- **Admins** manage merchants and the platform through a separate admin dashboard (defined later from screenshots of the old system).

## Product Purpose
Studyfuel lets students pre-order and pay for campus food so it's ready when they arrive. Success: a student goes from "hungry" to a paid order in under a minute and collects it without queueing; a merchant sees a clear queue of what to prepare next.

## Positioning
A campus-scoped pre-order system, not a delivery app. Only university-verified students can order (allowed email domain + email verification). Orders are collected in person at the stall and confirmed with a QR code. Any university can run it; the allowed email domains are config.

## Operating Context
- Students use it on their phone while walking between classes, often one-handed and in a hurry, sometimes outdoors in bright light.
- Merchants use it at a hot, busy stall counter during peak lunch hours, glancing between cooking and the screen.
- Pickup is in person: the order is confirmed at the counter with a QR code.
- Pickup timing: ASAP by default (merchant marks the order ready and the student is notified), with an optional scheduled pickup time slot.

## Capabilities and Constraints
Full feature list of the original system: `docs/Documentation of all report.doc` (local only). Its figures and an index are in `docs/reference/legacy-fyp/`, and Part V has test tables (StudyFuel 12, PartnerFuel 11, AdminFuel 31) usable as acceptance criteria.
- Student: register/login (email + password, university domain, email verification), reset/change password, edit profile; browse partners (opening days, business and break hours, contact details) and food (rating, description); "Popular foods" on home; search by keyword and by the partners' top 10 tags (multi-select); cart with quantity stepper (minimum 1); PayPal sandbox checkout showing pickup address and estimated pickup time; current/history orders with live status; QR pickup; rate each item 1–5 once, which updates the food's average rating; FAQ.
- Partner (merchant): dashboard (monthly sales for the last 3 months or the year, best sellers by share, rating distribution); food CRUD (name, tags, description, stock quantity, price, square-cropped image), quick enable/disable switch, swipe to delete; order tabs To prepare → Ready for pickup → History; mark an order ready; profile (owner, phone, shop name, email, address, tags, business hours, break hours with on/off, open days); the stall's QR code to save or print.
- Partners never self-register: the university onboards them, and an admin creates the account. The partner then sets their own hours and open days.
- Admin (web dashboard with side drawer and light/dark toggle): profile and password; totals (orders, members, revenue, products) and weekly/monthly/yearly sales charts; members (deactivate); partners (create, view, edit, deactivate, reset password); orders (list, detail with payment id); products (list, detail, deactivate). **Super Admin** additionally manages admins (create, edit, deactivate, reset password) and is the only one who can restore anything deactivated. New admin and partner accounts get a set-password email link, not the old shared default password.
- Currency: MYR (Malaysia).
- Payment: Stripe (test mode, in use) and PayPal sandbox drivers behind one server-side interface; FPX/TNG only if a test environment becomes available.
- QR pickup, as in the original: each partner has one static QR code (printed at the stall). The student scans it to confirm collection, and the server accepts it only for that student's own order at that partner, in the Ready state. Open decision: whether that's strong enough, since a photo of the printed code works from anywhere.
- Open decision: roles. The original had Super Admin and Admin as separate levels. Decide in the AF phase whether that is a fourth role or a permission on admin.
- Open decision: one order per partner. In the original, one order could include food from several stalls, each item with its own status. Decide in P4 whether checkout should split the cart into one order per partner.
- Open decision: which phase adds scheduled pickup. Feature parity with the old app comes first.

## Brand Commitments
- Names: Studyfuel (student role and the app itself), PartnerFuel (merchant role), AdminFuel (admin). Logos are in `brand/`.
- Colours kept from the original brand: green `#7ED957`, blue `#004AAD`, grey `#808080`. These match the Studyfuel logo exactly.
- The PartnerFuel (red/purple) and AdminFuel (cyan/red) colours appear only in their logos, never as UI accent colours, because red is reserved for errors and cancelled orders.
- The logo mark is "SF" in angular italic letters with a ribbon. It needs a vector (SVG) redraw for the app icon and splash screen, and the user signs off on the redraw.
- Typeface: Inter (replaces the original Poppins).

## Evidence on Hand
- The old app's screens, flow and assets are in `legacy/` (product images, stall images, logo, PayPal mark). Reference only.
- No real merchants, menus, prices, reviews or usage numbers exist. Demo data must be clearly fictional and never presented as real stalls or real reviews.

## Product Principles
1. Speed to a paid order beats browsing delight. Every extra tap between "hungry" and "paid" needs a reason.
2. Order status is the core: a student and a merchant must always agree on what state an order is in.
3. The server is the truth for prices, totals, roles and order state; the app only displays them.
4. Built for glancing: readable at arm's length, in sunlight, at a busy counter.

## Accessibility & Inclusion
Target WCAG 2.2 AA contrast and 48dp touch targets. The brand green `#7ED957` is too light for text or icons on white, so it must be paired with dark text or used as a fill, never as text on a light background.
