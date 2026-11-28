# Studyfuel

University food pre-order system: students order ahead and collect at campus stalls without queueing, partners (stalls) prepare orders, and admins run the platform. A 2026 rebuild of a 2023-24 diploma final-year project.

- `app/`: Flutter app for every role (student and partner), Android first
- `backend/`: Laravel API + PostgreSQL in Docker
- `docs/`: QA reports and reference material

See `PRODUCT.md` for what the product is and `CLAUDE.md` for the stack and conventions. Each folder's README has its run instructions.

## Original project history
`main` is the rebuild. The original FYP code is preserved, with its full commit history and authorship, on archive branches:

| Branch | Original project |
|---|---|
| `archive/studyfuel` | Student app (Flutter); tag `archive/studyfuel-final` |
| `archive/partnerfuel` | Partner (merchant) app (Flutter); tag `archive/partnerfuel-final` |
| `archive/adminfuel` | Laravel API + admin website; tag `archive/adminfuel-final` |

Two side lines that the original repositories never merged (student `modified_version`, Laravel `API-Test`) are folded into their archive branch as a history-only merge. Their commits are kept, and the final code is unchanged.

These histories were rewritten before import to remove credentials and config (Firebase keys and app config, the PayPal sandbox secret, a bundled binary), so their commit IDs differ from the original repositories. They are read-only reference; nothing on `main` depends on them.
