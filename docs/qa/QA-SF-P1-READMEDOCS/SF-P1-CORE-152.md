---
issue_id: "SF-P1-CORE-152"
name: "README and case study facts hold"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Versions, counts, 2023-24 facts, links to code, images, placeholder and kept sections in README.md and docs/case-study.md are accurate, with the two Bugs and five Wishlist items excepted.

**Test case:** Traced each claim: composer.json (Laravel ^13.17, PHP ^8.3, Sanctum ^4.0, Filament ^5.12, Stripe ^23.1, Pest ^4.7), pubspec (Dart ^3.14.0, material_ui, riverpod, go_router, dio), app/README (Flutter 3.50.1, Pixel_10, Node 22+), docker-compose.yml (postgres:18, 127.0.0.1 ports), Dockerfile (frankenphp 1.14-php8.5), `backend/app/Payments/` drivers, 11 integration `*_test.dart` files, no `.github`, 36 Playwright `test(` sites in 6 specs, 47 QA folders, the three archive tags, `ADMIN_DEMO_PASSWORD`, 72 h invite (`expire` 4320), audit log "never edited or deleted" (af-p1-accounts.md:23). Legacy facts against the 2023-24 report (converted from the .doc): 7 objectives and the three limits, "queue/crowd" framing, MySQL on Laragon, Firebase for members and partners, rider work in the future list, 12 + 11 + 31 manual cases; and against `legacy/` (firebase_core/firebase_auth, flutter_paypal_checkout with a client id and secret in `lib/payment/paypal.dart`, `DB_CONNECTION=mysql`). Opened the three PNGs.

**Result:** All true. Every old fact is labelled 2023-24 (section header rule, table column, "2023-24 objectives"). No names, emails, phone numbers, IDs, passwords, keys or secrets in README.md, case-study.md or the images (grep for student-password, merchant-password, demo-footage-pass, sk_, whsec, phone patterns: none; images show fictional stalls, "FA" initials, no URL bar or tokens). Captions match: student Menu home, partner Sales (Today tab, revenue, top foods), admin Dashboard (7 days). The demo video comment `<!-- DEMO VIDEO: PO pastes the GitHub user-attachments link here -->` and a visible "coming soon" line are present; "Local ports" and "Original project history" with the tag table are byte-identical to HEAD. Pest 1534+1, Flutter 1761 and 22/22 are external inputs, not re-run. The Playwright number and the "no automated tests" claim are logged separately as bugs.

**Conclusion:** Pass for everything except SF-P1-CORE-140 and SF-P1-CORE-141.
