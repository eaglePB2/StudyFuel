---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 3
wishlists: 2
passes: 7
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (architecture diagrams)

**Verdict: FAIL.** Fact-check of the new `docs/architecture/` pack (21 SVGs, HTML sources, README). The diagrams themselves match the code: order lifecycle, ERDs, sequences, deployment and use cases all checked out. Three documentation facts are wrong: eight "Derived from" line numbers point past the end of their file, the admin note says admins can delete nothing (they can delete FAQ entries and tags), and diagram 02 labels two links HTTPS with no source. Two wishlist items cover citation upkeep and an unsourced sentence.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-121](SF-P1-CORE-121.md) | Derived-from cites lines past file end | Medium | None |
| [SF-P1-CORE-122](SF-P1-CORE-122.md) | README says admins can delete nothing | Medium | None |
| [SF-P1-CORE-123](SF-P1-CORE-123.md) | Containers diagram labels HTTPS, repo shows HTTP | Medium | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-124](SF-P1-CORE-124.md) | Line-number citations will rot | Low | None |
| [SF-P1-CORE-125](SF-P1-CORE-125.md) | Unsourced diploma claim, stale CLAUDE.md | Low | None |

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

## 4. Scope and method

Subject: untracked `docs/architecture/` (21 SVG, 21 `src/*.html`, README.md) on branch `claude/vibrant-edison-50f7d3`, HEAD fc358dd. No code changed; documentation fact-check, not a refactor, no `shortcut:` comments, no app UI changed so no axe run (diagrams are static images). Method: extracted all text from each SVG; read `routes/api.php`, `web.php`, all 25 migrations, enums, models, controllers, services, policies, compose files, runners, `app_config.dart` and the cited Dart files; rendered 06, 04b and 07b and read them for arrow direction; script checked every `file:line` in README and SVGs against real file length; headless Chromium measured every text box against its shape and logged network requests; `self_check.py --offline` on all sources. Item ids 121 to 139 reserved for this round; 121 to 132 used.

## 5. Not checked

Arrow topology of the 18 diagrams I did not render (their labels, routes, tables and numbers were checked against code, direction was inferred from the layout and the text). Visual quality beyond text fit (the lead eyeballed 03a, 07a-checkout, 05a, 04a and 09). About 35 of the roughly 70 line citations were spot-read; the rest only range-checked. The diploma-version sentence in the README (see SF-P1-CORE-125). Production deployment, which the repo does not describe.

## 6. Re-audits

None yet.
