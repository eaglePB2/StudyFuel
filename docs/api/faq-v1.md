# FAQ API v1 (AF-P2)

The contract between `backend/` and `app/` for the student FAQ, which admins edit in the panel (`docs/admin/af-p2-catalogue.md`). Base URL: `{API_BASE_URL}/v1`. Conventions are in `auth-v1.md`.

## `GET /faq`
**Public**: no token, no role. Throttled **60/min per IP** (429 `throttled`, as in `auth-v1.md`).

**200**
```json
{ "data": [ { "id": 1, "name": "Ordering & pickup", "entries": [ { "id": 4, "question": "How do I order?", "answer": "Add food from one stall..." } ] } ] }
```
- Categories are ordered by `position` (ties by `id`), and entries by `position` within their category.
- Only **published** entries are included. A category with no published entries is left out, so `data` may be `[]`.
- `answer` is plain text (up to 2000 characters), `question` up to 200. No markup.
- The response carries `Cache-Control: public, max-age=300`. A change by an admin therefore reaches the app within about 5 minutes (or the app's own cache).

## App notes
- The FAQ screen fetches this on open, shows section headers per category, and caches the last good response locally so it works offline.
- The first FAQ is seeded by the migration from the text the app used to ship; admins edit it from then on.
