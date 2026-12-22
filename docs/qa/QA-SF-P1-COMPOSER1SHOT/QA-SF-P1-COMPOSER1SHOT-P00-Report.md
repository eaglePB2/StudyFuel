---
phase: "P1"
module: "CORE"
date: "2026-12-22"
auditor: "Ian"
bugs: 0
wishlists: 2
passes: 3
tags: [QA, Architecture-Review, Release-Candidate]
sign-off: false
---
# SF-P1 Foundation — Core (one-shot composer service)

**Verdict: PASS.** Audit of commit 29b2356 (SF-P1-CORE-083 fix). A one-shot `composer` service installs `backend/vendor/` before `app` starts, so the first `docker compose up -d` on a fresh clone no longer races the healthcheck. No bug found. Two Low wishlist items: the `vendor/autoload.php` guard never refreshes a stale vendor, and `app` started without its dependencies fails with an unhelpful error. The 947 s fresh-clone run is the builder's evidence; I did not rerun it.

## 1. Bugs and vulnerabilities

None.

## 2. Wishlist

| Finding | Title | Severity | Issue |
|---|---|---|---|
| [SF-P1-CORE-107](SF-P1-CORE-107.md) | Vendor guard never refreshes stale vendor | Low | None |
| [SF-P1-CORE-108](SF-P1-CORE-108.md) | App without composer fails opaquely | Low | None |

## 3. Verified behaviours

| Finding | Title |
|---|---|
| [SF-P1-CORE-109](SF-P1-CORE-109.md) | Compose graph and overlay correct |
| [SF-P1-CORE-110](SF-P1-CORE-110.md) | Install ordering and partial install safe |
| [SF-P1-CORE-111](SF-P1-CORE-111.md) | record.mjs flow and docs accurate |

## 4. Scope and method

Files: docker-compose.yml, backend/docker/entrypoint.sh, backend/Dockerfile, backend/README.md; read against tools/demo-footage/record.mjs and compose.rec.yml. Ran `docker compose config -q` and the merged `config` with the rec overlay (Compose v5.8.1). No container started, per the brief. Diff is 22 lines, so no second-pass skill. No `shortcut:` comments. No UI change, so no axe run. Not a refactor. Pest not run (config-only change; the compose-file test reads compose.rec.yml and docker-compose.yml text and is unaffected). IDs continue from 106.

## 5. Not checked

The 947 s fresh clone, 1.06 s, 0.86 s and 43.8 s timings (builder's numbers). An interrupted install on a real bind mount (reasoned from Composer's order of steps). Two stacks (studyfuel and a recorder project) first-starting at the same time on one empty `backend/vendor`. `up -d --wait`, which nothing in the repo uses.

## 6. Re-audits

None yet.
