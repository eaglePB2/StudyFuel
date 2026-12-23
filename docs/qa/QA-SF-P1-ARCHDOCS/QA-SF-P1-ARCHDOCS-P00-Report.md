---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 3
wishlists: 4
passes: 8
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (architecture diagrams)

**Verdict: PASS (re-audit 2026-12-23).** The three documentation bugs from the first round are fixed: no citation points past the end of a file, the admin delete note is correct, and diagram 02 says HTTP on the two local links. All 82 `path:line` citations were re-checked, all 21 SVGs match their HTML sources, and every file parses. Four Low wishlist items remain, two of them new and caused by the fixes (legend wording, small range nits).

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-121](SF-P1-CORE-121.md) | Derived-from cites lines past file end (closed) | Medium | None |
| [SF-P1-CORE-122](SF-P1-CORE-122.md) | README says admins can delete nothing (closed) | Medium | None |
| [SF-P1-CORE-123](SF-P1-CORE-123.md) | Containers diagram labels HTTPS, repo shows HTTP (closed) | Medium | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-124](SF-P1-CORE-124.md) | Line-number citations will rot | Low | None |
| [SF-P1-CORE-125](SF-P1-CORE-125.md) | Unsourced diploma claim, stale CLAUDE.md | Low | None |
| [SF-P1-CORE-133](SF-P1-CORE-133.md) | Legend says blue means HTTPS | Low | None |
| [SF-P1-CORE-134](SF-P1-CORE-134.md) | Fix wording and range nits | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-126](SF-P1-CORE-126.md) | Order lifecycle matches code |
| [SF-P1-CORE-127](SF-P1-CORE-127.md) | ERDs match the migrations |
| [SF-P1-CORE-128](SF-P1-CORE-128.md) | Sequences match routes and code |
| [SF-P1-CORE-129](SF-P1-CORE-129.md) | Deployment matches compose files |
| [SF-P1-CORE-130](SF-P1-CORE-130.md) | Context and component diagrams match |
| [SF-P1-CORE-131](SF-P1-CORE-131.md) | Use cases and flows match |
| [SF-P1-CORE-132](SF-P1-CORE-132.md) | SVGs valid and self-contained |
| [SF-P1-CORE-135](SF-P1-CORE-135.md) | Citations and SVG sync after fix |

## 4. Scope and method

Subject: untracked `docs/architecture/` (21 SVG, 21 `src/*.html`, README.md) on branch `claude/vibrant-edison-50f7d3`, HEAD fc358dd. No code changed; documentation fact-check, not a refactor, no `shortcut:` comments, no app UI changed so no axe run (diagrams are static images). Method: extracted all text from each SVG; read `routes/api.php`, `web.php`, all 25 migrations, enums, models, controllers, services, policies, compose files, runners, `app_config.dart` and the cited Dart files; rendered 06, 04b and 07b and read them for arrow direction; script checked every `file:line` in README and SVGs against real file length; headless Chromium measured every text box against its shape and logged network requests; `self_check.py --offline` on all sources. Item ids 121 to 139 reserved for this round; 121 to 135 used.

## 5. Not checked

Arrow topology of the 18 diagrams I did not render (their labels, routes, tables and numbers were checked against code, direction was inferred from the layout and the text). Visual quality beyond text fit (the lead eyeballed 03a, 07a-checkout, 05a, 04a and 09). About 35 of the roughly 70 line citations were spot-read; the rest only range-checked. The diploma-version sentence in the README (see SF-P1-CORE-125). Production deployment, which the repo does not describe.

## 6. Re-audits

**Re-audit 2026-12-23 (HEAD f08101f plus uncommitted working-tree changes): PASS.** `git diff` touches three files: README.md, 02-containers.svg, src/02-containers.html. SF-P1-CORE-121, -122, -123 closed (see each item's History). Checks run:

- Citations: script over README, src/*.html and SVGs found 82 `path:line` hits, 0 past end of file, 0 unresolved. Read the cited lines for every changed range (OrderController 64-84, 140-146; PartnerOrderController 40-76; Refunds 28-75; StripeWebhookController 28-62; StripeGateway 55-118; OrderCapture 27-100, 64-66, 115-151; api.php 30-65, 99-106, 45-65, 59-62, 61, 67-97, 68-72, 32-41, 33/37-39/46-47; EmailVerificationController 17-30; EmailCodes 26-82; RegisterRequest 40-47) and the unchanged ones (Order.php, User.php, AppServiceProvider.php, bootstrap/app.php, config files, Dart files). All support their claim. Only 02 src changed, and the SVG was regenerated (text of all 21 src SVGs equals their committed SVG).
- HTTPS claims: PayPal at `PayPalGateway.php:169-171` (https host). Stripe: StripeClient with no `api_base` override in app, config, env or compose, so the SDK default https://api.stripe.com applies; SDK not installed locally, so not read.
- XML parse 21/21; `self_check.py --offline` 21/21 OK.
- Regressions: none found in the other 20 diagrams (unchanged). New Low items 133 and 134 come from the fixes. SF-P1-CORE-124 and -125 stay open.

Issue drafts for 121 to 123 are marked CLOSED; do not post. The wishlist draft covers 124, 125, 133, 134.
