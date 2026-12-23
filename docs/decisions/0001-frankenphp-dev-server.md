# 0001. Serve the backend in dev with FrankenPHP instead of `php artisan serve`

- Status: Accepted
- Date: 2026-11-30
- Scope: development only. The production server choice is not decided by this record.

## Context

The Flutter app on the Android emulator (backend at `10.0.2.2`) showed random "Something went wrong. Please try again." on browse screens.

Root cause: `php artisan serve` is the PHP built-in CLI server. Its responses use `Connection: close` with no `Content-Length`, so the body ends only when the socket closes. Through the emulator NAT about 7% of responses lost their final byte.

Evidence:
- Raw `toybox nc` fetches from the emulator: 4 of 60 responses were 2041 bytes instead of 2042. From the host: 0 of 200.
- In the app, Dio threw `FormatException: Unexpected end of input (at offset 1821)`, which became `DioExceptionType.unknown`, then `ApiUnknownException`, then the generic error copy.

Requests were also slow (about 2 s each). One register took 24 s, above the app's 15 s `receiveTimeout`.

## Decision

Serve the API with FrankenPHP 1.14 (`dunglas/frankenphp:1.14-php8.5`) in plain `frankenphp php-server --root public/ --listen :8000 --access-log` mode ([backend/Dockerfile](../../backend/Dockerfile): the `FROM` and `CMD` instructions). This is the option Laravel 13 documents for FrankenPHP ([deployment.md](https://github.com/laravel/docs/blob/13.x/deployment.md): `frankenphp php-server -r public/`).

The base image's healthcheck targets the Caddy admin port 2019, which `php-server` disables. The Dockerfile therefore sets its own `HEALTHCHECK` on `/up` (the `HEALTHCHECK` instruction).

Cold-start follow-up (QA SF-P1-COLDSTART): the first `/up` boots Laravel from the bind mount with an empty opcache, which took 244 s right after a reboot. The healthcheck therefore has `--start-period=300s` (probes inside it are not counted as failures, and `--start-interval=5s` makes the container healthy on the first success), and [php-dev.ini](../../backend/docker/php-dev.ini) sets `max_execution_time=300` so that first request is not killed at the 30 s default. `composer install` is not part of app startup: a one-shot `composer` compose service runs it first and `app` waits for it with `service_completed_successfully` ([docker-compose.yml](../../docker-compose.yml)).

## Alternatives rejected

- **Laravel Octane with the FrankenPHP driver.** Worker mode keeps state between requests, needs a Composer package and brings leak/reset concerns. Overkill for dev.
- **nginx + php-fpm.** Two containers plus config: more moving parts for the same framing fix.
- **Keep `artisan serve` and add client-side retry in the app/tests.** Hides a server bug. It was tried in the integration test and removed.

## Follow-on findings (QA SF-P1-DEVSERVER)

Source: [docs/qa/QA-SF-P1-DEVSERVER/](../qa/QA-SF-P1-DEVSERVER/SF-P1-DEVSERVER-00-Report.md).

After the switch, responses carry `Content-Length` (verified 20/20) and Pest passed 207 tests. Register was still slow, 1.5-4.3 s with spikes up to 33 s, for two reasons:

1. **Synchronous mail.** `EmailCodeNotification` was sent inline, costing 1.0-3.6 s. It is now `ShouldQueue` + `afterCommit` ([EmailCodeNotification.php](../../backend/app/Notifications/EmailCodeNotification.php) lines 12 and 21). A new `queue` compose service runs `queue:work --tries=3 --sleep=1` on the database queue connection (`QUEUE_CONNECTION=database` in [backend/.env.example](../../backend/.env.example); the `queue` service in [docker-compose.yml](../../docker-compose.yml)).
2. **Opcache timestamp checks.** Opcache revalidated timestamps every 2 s across about 360 files on the Windows bind mount. Originally fixed with `opcache.validate_timestamps=0` in [backend/docker/php-dev.ini](../../backend/docker/php-dev.ini). **Superseded by SF-P1-CORE-022:** the ini now sets `opcache.validate_timestamps=1`, because 0 served stale code silently. The 2 s revalidation stays on.

Result: register takes 0.49-0.55 s.

Emulator integration tests: before, 3 of 6 passed (failures tied to register timeouts and missed taps). After, 6 of 6 passed (auth about 52 s, browse about 47 s). Tap flakiness was fixed separately in `app/integration_test/support/helpers.dart` (`pumpUntilHittable`).

## Consequences

- Responses are properly framed, so the emulator truncation bug is gone at the source.
- **Reload cost.** With timestamp checks on (SF-P1-CORE-022), edits to PHP, Blade and config reach the `app` container without a restart. Only the `queue` worker keeps its classes in memory and needs `docker compose restart queue` after a code change. A change to `php-dev.ini` needs one image rebuild (`docker compose up -d --build`).
- **Mail failure no longer rolls back register.** The job fails into `failed_jobs` and the user can use resend. The `queue` service has `restart: unless-stopped` (SF-P1-CORE-023, closed).
- Dev only: no TLS, no worker tuning. Production hosting needs its own decision.
