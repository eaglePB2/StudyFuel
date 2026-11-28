# Studyfuel backend

Laravel 13 API (PHP 8.5) on PostgreSQL 18. Everything runs in Docker; no local PHP needed.
Phase SF-P1 (foundation): skeleton only. Auth, browse, cart and orders are added in later phases.

## Start

From the repo root:

```powershell
docker compose up -d
docker compose exec app php artisan migrate --seed
```

That is the whole setup. On first start the `app` container creates `backend/.env` from
`.env.example`, runs `composer install` and generates `APP_KEY` (see `docker/entrypoint.sh`).
The first start takes a few minutes (image build + composer); later starts take seconds.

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

`php artisan migrate --seed` creates one verified user per role. Re-running is safe.

| Role | Email | Password |
|---|---|---|
| student | student@studyfuel.test | student-password |
| merchant | merchant@studyfuel.test | merchant-password |
| admin | admin@studyfuel.test | admin-password |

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
  (comma-separated). Config only; enforced at registration in P2.
- Auth is Laravel Sanctum (installed with `php artisan install:api`). No endpoints yet besides `/api/health`
  and the stock `/api/user`.
- Mail: `MAIL_MAILER=smtp` to `mailpit:1025`; open Mailpit to see it.

## Decisions

- **PHP image:** the official `php:8.5-cli` (Debian) image plus `pdo_pgsql` and `pcntl`, with Composer copied from
  the official `composer` image. Official, maintained, nothing else to trust. 8.5 is the newest PHP that
  Laravel 13 supports (`php ^8.3`). The app is served by `php artisan serve` with 4 workers: fine for dev, **not**
  a production setup (production needs php-fpm or Octane behind a real web server).
- **Dev hot reload:** `./backend` is bind-mounted into the container; edits apply on the next request. Bind mounts
  from Windows are slower than native; if that bites, move the repo into WSL2.
- **PostgreSQL 18**, named volume, healthcheck; `app` waits for `db` to be healthy.
- **Packages:** only Sanctum (required) and Pest + `pest-plugin-laravel` (test runner, as requested), on top of the
  Laravel skeleton. The skeleton's frontend tooling (Vite, `package.json`, welcome page) and its agent-instruction
  files were removed: this is an API only.
- Credentials in `docker-compose.yml` and `.env.example` are local dev values. Never reuse them anywhere real.
