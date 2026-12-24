---
phase: "P1"
module: "CORE"
date: "2026-12-23"
auditor: "Ian"
bugs: 0
wishlists: 6
passes: 8
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Docs wishlist

**Verdict: PASS.** No bug. The nine closed wishlist items (124, 125, 133, 134, 142 to 146) are fixed as written, and the new citation script runs clean on 168 citations and does catch a wrong method. Four new wishlist items remain: one stale driver sentence in checkout-v1.md, an overstated "Stripe only" in CLAUDE.md, a 28-day claim that holds for one stall, and the narrow reach of the script.

## 1. Bugs and vulnerabilities

| Finding | Title | Severity | Issue |
|---|---|---|---|
| None | No bug found | None | None |

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-153](SF-P1-CORE-153.md) | checkout-v1 says only paypal works | Medium | None |
| [SF-P1-CORE-154](SF-P1-CORE-154.md) | CLAUDE.md says Stripe only | Low | None |
| [SF-P1-CORE-155](SF-P1-CORE-155.md) | Footage caption says 28 days for all | Low | None |
| [SF-P1-CORE-156](SF-P1-CORE-156.md) | Citation script checks one file only | Low | None |
| [SF-P1-CORE-165](SF-P1-CORE-165.md) | Citation script skips lowercase short forms | Low | None |
| [SF-P1-CORE-166](SF-P1-CORE-166.md) | QA notes still say Stripe only | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-157](SF-P1-CORE-157.md) | Citation check script works |
| [SF-P1-CORE-158](SF-P1-CORE-158.md) | Class::method cites are accurate |
| [SF-P1-CORE-159](SF-P1-CORE-159.md) | Stripe wording and Facts bullet true |
| [SF-P1-CORE-160](SF-P1-CORE-160.md) | Legend and 06 rows consistent |
| [SF-P1-CORE-161](SF-P1-CORE-161.md) | Counts, dates and links true |
| [SF-P1-CORE-162](SF-P1-CORE-162.md) | Queue worker never resolves gateway |
| [SF-P1-CORE-163](SF-P1-CORE-163.md) | Backend README and partner text true |
| [SF-P1-CORE-164](SF-P1-CORE-164.md) | Closed items and file scope |

## 4. Scope and method

Subject: `git diff main...HEAD` on branch `claude/docs-wishlist-292978`, HEAD 6095a07 (one commit, 23 files: docs, READMEs, CLAUDE.md, two SVG and HTML sources, `tools/docs/check-citations.mjs`). Documentation fact-check against code, not a refactor, no `shortcut:` comment beyond one in the script (nested braces), no app UI changed so no axe run, no e2e. Tests run: `node tools/docs/check-citations.mjs` (OK, 168 citations) plus a scratch-file negative test of the script. Read about 40 cited methods and the diffs of every touched file. Item ids 153 to 164.

## 5. Not checked

Whether the remaining unchanged `Class::method` text in src/*.html footers is accurate (only the 06 rows were read). Rendering of the two SVGs (text diff only). Real Stripe behaviour. The closing-note claim that the SVGs were regenerated with `export_svg.py` (the diff shows matching text only).

## 6. Re-audits

**2026-12-23 (e7ac658): PASS.** No bug. Items 153, 154, 155, 156 are Closed (154 as accepted by PO decision: PayPal docs and the driver stay until the driver code is removed; CLAUDE.md keeps "Stripe only"; correction 2026-12-24, SF-P1-CORE-166: superseded by re-audit 2 below, CLAUDE.md:20 now says Stripe in use and PayPal sandbox driver kept). `node tools/docs/check-citations.mjs` runs clean on 192 citations in 43 files (README, 21 src HTML, 21 SVG); a negative test caught 5 of 6 planted bad cites, the sixth is new item 165 (Low). PRODUCT.md: only line 36 changed (PayPal sandbox to Stripe test mode); lines 31 and 50 still say PayPal as old-system description, left by the same decision. The README citation note matches the script. Minor: closing line in 156 says 190 citations, actual 192.

**2026-12-23 (ac27698, re-audit 2): PASS.** No bug. PO changed decision 154: the PayPal driver stays. CLAUDE.md:20 and :44, PRODUCT.md:36 and docs/architecture/README.md:198 now name Stripe (in use), PayPal sandbox and the fake driver behind `PaymentGateway`, matching PaymentServiceProvider.php:26-32 and config/services.php:31-32. No "Stripe only" remains in those three files; the AF-P3 row dropped "(Stripe)". PRODUCT.md differs from main on line 36 only. Items 154 and 156 are accurate (156: 192 citations). `node tools/docs/check-citations.mjs`: OK, 192 citations in 43 files. New item 166 (Low): older QA notes still say "Stripe only". Item 165 stays Open.

**2026-12-24 (661b144, QA-SF-P1-LOWBATCH): PASS.** Items 165 and 166 are Closed (165: the citation script now matches short cites in any directory case and reports unclaimed `.php::` text; 166: dated correction notes added). Fix commit 661b144.
