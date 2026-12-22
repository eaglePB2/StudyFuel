# Studyfuel backend

Laravel 13 API (PHP 8.5) on PostgreSQL 18. Everything runs in Docker; no local PHP needed.
Phases so far: SF-P1 (foundation), SF-P2 (auth API) and SF-P3 (browse API). Cart and orders are added in later phases.

## Start

From the repo root:

```powershell
docker compose up -d
docker compose exec app php artisan migrate --seed
```

That is the whole setup. On first start the `app` container creates `backend/.env` from
`.env.example` and generates `APP_KEY` (see `docker/entrypoint.sh`). A one-shot `composer` service
installs `backend/vendor/` first and `app` waits for it, so the first `docker compose up -d` returns
only when everything is up (exit 0, no second run needed). On a Windows bind mount that first install
can take 20+ minutes; later starts skip it and take seconds.

Check it:

```powershell
curl http://localhost:8000/api/health   # {"status":"ok","db":"ok"}
```

| What | URL |
|---|---|
| API | http://localhost:8000 (`GET /api/health`) |
| Adminer (DB browser) | http://localhost:8080 — System `PostgreSQL`, Server `db`, user/password/database `studyfuel` |
| Mailpit (caught mail) | http://localhost:8025 |
| PostgreSQL from the host | `localhost:5432`, user/password/database `studyfuel` |

The Android emulator reaches the host machine at **`http://10.0.2.2:8000`** (not `localhost`).

Stop with `docker compose down` (data kept in the `pgdata` volume); `docker compose down -v` wipes the DB.
If a host port is taken, override it: `APP_PORT`, `DB_PORT`, `MAILPIT_UI_PORT`, `ADMINER_PORT`
(e.g. `$env:DB_PORT=5433; docker compose up -d`). The defaults were free when this was set up.

## Seeded test users (dev/test values only)

`php artisan migrate --seed` creates one verified user per role. Re-running is safe. Local and testing only: with `APP_ENV=production` the seeder creates nothing.

| Role | Email | Password |
|---|---|---|
| student | student@studyfuel.test | student-password |
| merchant | merchant@studyfuel.test | merchant-password |
| admin (super admin) | admin@studyfuel.test | the value of `ADMIN_DEMO_PASSWORD` in your `.env` (not seeded when empty) |

## Auth API

The contract is [`docs/api/auth-v1.md`](../docs/api/auth-v1.md) (source of truth: request/response shapes, error
codes). Base path `/api/v1/auth`; send `Accept: application/json` and `Authorization: Bearer <token>`.

| Method | Path | Auth | Throttle | Success |
|---|---|---|---|---|
| POST | `/register` | – | – | 201 `{token, user}` |
| POST | `/login` | – | 5/min per email+IP | 200 `{token, user}` |
| POST | `/logout` | bearer | – | 204 (current token only) |
| GET | `/me` | bearer | – | 200 `{user}` |
| POST | `/email/verify` | bearer | – | 200 `{user}` |
| POST | `/email/resend` | bearer | 1/min per user | 202 |
| POST | `/password/forgot` | – | 3/min per IP | 202 (always) |
| POST | `/password/reset` | – | 5/min per IP | 204 (revokes all tokens) |

Errors: 422 field errors (Laravel default) or `{message, code}` (`invalid_credentials`, `invalid_code`,
`code_expired`, `too_many_attempts`); 401 `unauthenticated`; 403 `account_deactivated` / `email_unverified`;
429 `throttled` with `retry_after`. The enum is `app/Enums/ApiError.php`.

**Email codes** (verify and reset share `app/Services/EmailCodes.php`): 6 digits, stored hashed in `email_codes`
(one row per user+purpose, replaced on reissue), valid 15 minutes, burned after 5 wrong attempts, deleted on use.
A burned code stays burned (`too_many_attempts`, even for the right code) until a new one is requested.

**Reading codes locally:** mail is caught by Mailpit. Register or request a reset, then open
http://localhost:8025 and read the 6-digit code from the newest message.

The `verified` route middleware is replaced by `app/Http/Middleware/EnsureEmailIsVerified.php` (JSON 403
`email_unverified`); `active` (`EnsureAccountActive`) returns 403 `account_deactivated` and sits on every
authenticated auth route. No route needs `verified` yet; ordering (P4) will.

## Browse API

The contract is [`docs/api/browse-v1.md`](../docs/api/browse-v1.md). Read-only, base path `/api/v1`. Every route needs a
bearer token, an active account and a verified email (`auth:sanctum`, `active`, `verified`); any role may read.

| Method | Path | Success |
|---|---|---|
| GET | `/merchants` | 200 `{data: MerchantSummary[]}` (visible shops, open now first, then name; not paginated) |
| GET | `/merchants/{id}` | 200 `{data: Merchant}` (adds description, address, phone, email, `hours`) |
| GET | `/foods` | 200 paginated `{data: FoodSummary[], links, meta}` |
| GET | `/foods/{id}` | 200 `{data: Food}` (adds description, tags, stock, full merchant summary) |
| GET | `/tags/popular` | 200 `{data: [{slug, name, food_count}]}` (top 10 by visible foods, ties by name) |

`GET /foods` query parameters (all optional, combinable; invalid input is a 422):

| Param | Meaning |
|---|---|
| `q` | Case-insensitive substring of food name or shop name (trimmed, max 100). `%`, `_` and `\` match literally. |
| `tags[]` | Tag slugs (max 20), any-match. Unknown slugs are ignored, but if every slug is unknown the result is empty. |
| `merchant_id` | Only this shop's food. |
| `sort` | `popular` (default: rating desc, rating count desc, name), `name`, `price` (then name). Ties end on id. |
| `per_page` | 1 to 50, default 20. |

Unknown, inactive or non-numeric ids return 404 `{message, code: "not_found"}`; so does any unknown `/api` route.
Inactive shops and food never appear anywhere (lists, details, derived tags, popular-tag counts).

`is_open_now` is computed on the server from `merchant_hours` (one row per open day) in the campus timezone,
`STUDYFUEL_TIMEZONE` (default `Asia/Kuala_Lumpur`, `config('studyfuel.timezone')`). Rules and boundaries:
`app/Support/OpeningHours.php`. A shop's tags are derived from its active foods.

**Demo data:** `php artisan migrate --seed` also runs `BrowseDemoSeeder`: 4 fictional "(demo)" shops plus 1 inactive
shop, 20 foods and 10 tags, with every state present (closed today, lunch break 12:00 to 14:00, open all day, an inactive
food, a sold-out food). No images, ratings stay 0. `merchant@studyfuel.test` owns Kopi Corner (demo); the other
shops belong to `demo-merchant-2` to `demo-merchant-5@studyfuel.test` (password `demo-merchant-password`).
Re-running is safe; hours are rebuilt, so "closed today" follows the weekday you seed on.

## Orders API

Order list, pickup token, ratings and food reviews: see [docs/api/orders-v1.md](../docs/api/orders-v1.md).

The stall actions come with PartnerFuel later. Until then, move a paid order along in local/testing only (the command
does not exist in production):

```
docker compose exec app php artisan orders:dev-advance SF-7K3Q9P ready   # preparing | ready | collected
# same from HTTP (local/testing only, no auth): POST /dev/orders/SF-7K3Q9P/advance {"status":"ready"}
```

## Tests

```powershell
docker compose exec app vendor/bin/pest
```

Tests run against the real **PostgreSQL** in a separate database, `studyfuel_test` (set in `phpunit.xml`,
wiped by `RefreshDatabase`), never against dev data. Why Postgres and not in-memory sqlite: production is
Postgres, and the `role` column relies on a CHECK constraint that sqlite would not reproduce faithfully.

`studyfuel_test` is created by `docker/initdb/01-test-database.sql` when the DB volume is first created.
If your volume is older than that script, create it once:

```powershell
docker compose exec db createdb -U studyfuel studyfuel_test
```

## Layout notes

- `app/Enums/Role.php`: `student | merchant | admin`, cast on `User::$role`. `role` is **not** mass-assignable;
  only the seeder / an admin code path may set it, via `forceFill`.
- `config/studyfuel.php`: `allowed_student_email_domains`, from env `STUDYFUEL_STUDENT_EMAIL_DOMAINS`
  (comma-separated). Enforced at registration (exact, case-insensitive match on the part after `@`).
- Auth is Laravel Sanctum bearer tokens, one per device, expiring after 30 days. See "Auth API" below.
- Mail: `MAIL_MAILER=smtp` to `mailpit:1025`; open Mailpit to see it.

## Decisions

- **PHP image:** the official `dunglas/frankenphp:1.14-php8.5` image plus `pdo_pgsql` and `pcntl`, with Composer
  copied from the official `composer` image. 8.5 is the newest PHP that Laravel 13 supports (`php ^8.3`). The app is
  served by `frankenphp php-server` (plain HTTP on :8000, opcache on, not Octane): fine for dev, **not** a
  production setup (no TLS, no worker tuning).
- **Dev reload:** `./backend` is bind-mounted. Opcache re-checks file timestamps (`docker/php-dev.ini`,
  `validate_timestamps=1`), so edited PHP, Blade views and config are served without a restart. Only the `queue`
  worker keeps old classes in memory: run `docker compose restart queue` after a code change it uses. After
  `composer install/update` or a change to `php-dev.ini`, rebuild/restart (`docker compose up -d --build`).
- **Queue:** the `queue` service runs `queue:work`; verification and reset-code mail is queued (`ShouldQueue`), so
  register returns in about 0.5 s instead of waiting on mail rendering (1-3 s). The worker restarts on crash
  (`restart: unless-stopped`). A mail that fails 3 times lands in `failed_jobs` (`php artisan queue:failed`); the student
  can request the code again. The access log is on (`docker compose logs app`).
- **Why FrankenPHP, not `artisan serve`:** see [ADR 0001](../docs/decisions/0001-frankenphp-dev-server.md).
- **PostgreSQL 18**, named volume, healthcheck; `app` waits for `db` to be healthy.
- **Packages:** only Sanctum (required) and Pest + `pest-plugin-laravel` (test runner, as requested), on top of the
  Laravel skeleton. The skeleton's frontend tooling (Vite, `package.json`, welcome page) and its agent-instruction
  files were removed: this is an API only.
- Credentials in `docker-compose.yml` and `.env.example` are local dev values. Never reuse them anywhere real.
