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
- Student: register/login (email + password, university domain, email verification), browse merchants and food, search, tags, cart, PayPal sandbox checkout, current/past orders, QR pickup, rating, profile, FAQ.
- Merchant: order queue, order status updates, menu management (detailed later).
- Admin: separate dashboard (detailed later).
- Currency: MYR (Malaysia).
- Payment: PayPal sandbox now; FPX/TNG only if a test environment becomes available.
- Open decision: the QR direction. In the old app the student scanned a code at the counter; the alternative is that the student shows a QR code and the merchant scans it.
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
