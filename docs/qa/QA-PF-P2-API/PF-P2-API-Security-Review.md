# PF-P2 Menu API: security review (2026-12-03)

Scope: uncommitted PF-P2 backend diff (uploads, public media route, tag input, scoping). Method: read-only code review against the changed files.

**Result: no findings at confidence >= 8.**

Checked and clean:
- **Media route** (`routes/web.php:22`, `MediaController`): `dir` is the literal `foods`, `file` is an anchored UUID `.jpg` pattern, so traversal and other dirs never reach the controller (404). The path is never user-built beyond those two constrained segments.
- **Uploads** (`ImageService`): mime allowlist (jpeg/png/webp), 5 MB, header-only dimension check before GD allocates (8000 px side, 16 MP), full GD decode and JPEG re-encode (no EXIF/GPS, no polyglot payload survives). Stored name is server-generated `foods/{uuid}.jpg`; the client filename is never used.
- **Scoping**: every food lookup goes through `auth()->user()->merchant->foods()`; other shops' foods and deleted foods are 404. Role/no-shop is enforced by the `merchant` middleware on the route group.
- **Mass assignment**: `create`/`update` receive only `validated()` keys minus `tags`; `merchant_id`, `rating_*`, `image_path` cannot be set from the body.
- **Tag input**: normalised and regex-validated (`^[a-z0-9]+( [a-z0-9]+)*$`, 2-24) before `firstOrCreate` on slug; arrays and non-strings are rejected with `bail`.
- **SQL**: `q` is bound, LIKE wildcards escaped; counts and `lower(name)` use bindings. Raw `foods` queries filter `deleted_at`.
- **Soft delete**: `withTrashed()` is limited to capture, rating write and `OrderItem::food()`, which only act on order-owned rows.

Notes (below the reporting bar, informational):
- Name/description accept an embedded NUL and are cut there (QA MENU-012, Low wishlist). No injection impact.
- Name uniqueness is validation-only; a concurrent duplicate create can race (accepted by the contract).
- Image URLs are public by UUID, as the contract specifies.
