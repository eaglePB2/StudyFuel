# Profile API v1 (SF-P6)

The contract between `backend/` and `app/` for phase SF-P6 Profile & Support. Both sides build against this file; a change to it is a change to both. Base URL: `{API_BASE_URL}/v1`. Conventions (JSON, bearer token, error format) are in `auth-v1.md`; this phase extends its User resource.

## Decisions (agreed 2026-12-02)
- **Editable: name and phone.** Email is the login, stays on a university domain, and is read-only in P6.
- **Change password needs the current password** and revokes every other token; the device that changed it stays signed in. (A cookie/session login has no token of its own, so all personal tokens are revoked.)
- **Profile photo**: uploaded by the student, center-cropped and re-encoded by the server.
- **Order stats** on the profile: orders collected, member since.
- **FAQ and the theme setting live in the app.** No API for either.

## Access
Every endpoint: `auth:sanctum` and an active account (403 `account_deactivated`). Any role may use them (partners get a profile in PF), **except** `stats`, which is student only (403 `forbidden`). Email verification is **not** required: an unverified student may still fix a typo in their name.

## User resource (extended)
```json
{
  "id": 12, "name": "Aina Rahman", "email": "aina@student.example.edu",
  "phone": "+60123456789", "role": "student", "email_verified": true,
  "created_at": "2026-11-28T10:00:00Z",
  "avatar_url": "http://10.0.2.2:8000/avatars/9f1c…e2.jpg"
}
```
- `avatar_url` is `null` until a photo is uploaded. It is built from the **request's** host (as `return_url` in `checkout-v1.md`), so it works from the emulator. Every response that returns a User (login, `/me`, verify, below) includes it.
- The file name is a fresh random UUID on every upload, so the URL changes when the photo changes; the app can cache by URL.

## Data model
| Table | Change |
|---|---|
| `users` | add `avatar_path` (string, nullable): path on the `local` disk under `avatars/` |

## Endpoints

### `PATCH /me`, throttled 10/min per user
Body: any of `{ "name": "…", "phone": "…" }`.
- `name`: trimmed, required when present, max 100, no NUL or other control characters (422) (same rule as `register`).
- `phone`: the same Malaysian-mobile rule as `register` (strip spaces and dashes, accept `01…`/`601…`/`+601…`, store `+601…`), or `null` to clear it.
- Unknown fields, including `email` and `role`, are ignored.
- **200** `{ "user": User }`. **422** field validation.

### `PUT /me/password`, throttled 5/min per user
Body `{ "current_password": "…", "password": "…", "password_confirmation": "…" }`. `password` uses the same rules as `register` and must differ from the current one.
- **204**. Revokes every token of the user **except** the one that made this request.
- **422** `{message, errors: {current_password: [...]}}` when the current password is wrong (field validation shape, so the form can show it under the field).

### `POST /me/avatar`, throttled 10/min per user
`multipart/form-data` with one file field `avatar`: JPEG, PNG or WebP, at most 5 MB, at least 128×128 px.
- The server decodes it with GD, center-crops to a square, scales to 512×512 and saves a JPEG (quality 85). Re-encoding drops all metadata (EXIF, GPS). The original upload is never stored.
- The previous file is deleted after the new one is saved.
- **200** `{ "user": User }`. **422** field validation (type, size, dimensions, or a file GD can't decode).

### `DELETE /me/avatar`
Deletes the file and clears `avatar_path`. **200** `{ "user": User }`. No photo: **200**, no-op.

### `GET /avatars/{file}` (web route, outside `/api/v1`)
Serves a stored avatar with `Content-Type: image/jpeg` and `Cache-Control: public, max-age=31536000, immutable`. No auth: the UUID name is the access control, as with the profile photos in any chat app. `{file}` must match `{uuid}.jpg`, else 404; unknown file 404. Files are read from the `local` disk; no `storage:link` symlink is needed.

### `GET /me/stats` (student only)
**200**
```json
{ "data": { "orders_collected": 7, "member_since": "2026-11-28T10:00:00+08:00" } }
```
`orders_collected` counts the student's picked-up orders: status `collected`, or `refunded` with `collected_at` set (a refund after pickup does not lower it; a refund before pickup is not counted) (`orders-v1.md`). `member_since` = `users.created_at` in `config('studyfuel.timezone')`.

## Error codes added
None. All failures above use existing codes or field validation.

## App notes
- **Profile tab**: avatar (initials when `avatar_url` is null), name, email, stats line, then rows: Edit profile, Change password, Appearance (theme), FAQ, Log out.
- **Photo**: pick from gallery or camera with `image_picker` (`maxWidth`/`maxHeight` 1024 to keep uploads small); the server does the crop. Remove photo from the same sheet.
- **Change password**: on 204 the app stays signed in and says other devices were signed out.
- **Theme**: System / Light / Dark in `shared_preferences`, applied to `MaterialApp.themeMode` at start-up and live.
- **FAQ**: static list in the app, copy written fresh (never copied from `legacy/`). Expandable rows. Topics: what StudyFuel is, ordering and pickup with the QR, payment (PayPal), cancelling, ratings, account and password, contact.

## Out of scope for P6
Changing email, deleting the account, admin-edited FAQ (AF), partner profile screens (PF), push notification settings.
