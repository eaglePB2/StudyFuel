# Studyfuel

University food pre-order system: students order ahead and collect at campus stalls without queueing, partners (stalls) prepare orders, and admins run the platform. A 2026 rebuild of a 2023-24 diploma final-year project.

- `app/`: Flutter app for every role (student and partner), Android first
- `backend/`: Laravel API + PostgreSQL in Docker
- `docs/`: QA reports and reference material

See `PRODUCT.md` for what the product is and `CLAUDE.md` for the stack and conventions. Each folder's README has its run instructions.

## Local ports
`docker-compose.yml` publishes every port (API 8000, Postgres 5432, Mailpit UI 8025, Adminer 8080) on `127.0.0.1` only, so nothing is reachable from the LAN.
- Android emulator: works as is. `10.0.2.2` is Android's alias for the host's loopback (the app's default `http://10.0.2.2:8000/api`).
- Physical device: run `adb reverse tcp:8000 tcp:8000` and build the app with `API_BASE_URL=http://localhost:8000/api`. (Or temporarily change the `app` port binding in `docker-compose.yml` to `0.0.0.0`.)

## Original project history
`main` is the rebuild. The original FYP history (all commits and authors) is part of `main`'s history through a history-only merge that changed no files; `git log --first-parent` shows just the rebuild. The final state of each original project is tagged:

| Tag | Original project |
|---|---|
| `archive/studyfuel-final` | Student app (Flutter) |
| `archive/partnerfuel-final` | Partner (merchant) app (Flutter) |
| `archive/adminfuel-final` | Laravel API + admin website |

Browse one with `git checkout archive/studyfuel-final`, or open Tags on GitHub. Two side lines that the original repositories never merged (student `modified_version`, Laravel `API-Test`) are folded in as history-only merges: their commits are kept, and the final code is unchanged.

These histories were rewritten before import to remove credentials and config (Firebase keys and app config, the PayPal sandbox secret, a bundled binary), so their commit IDs differ from the original repositories. They are read-only reference; nothing on `main` depends on them.
