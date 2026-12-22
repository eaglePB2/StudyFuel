#!/bin/sh
# Makes a fresh clone runnable with `docker compose up -d`: no manual .env / composer / key steps.
# vendor/ is installed by the one-shot `composer` service, which `app` waits for (docker-compose.yml); not here, so the
# slow first install can never outlive the app healthcheck's start-period.
set -e

[ -f .env ] || cp .env.example .env
grep -q '^APP_KEY=.\+' .env || php artisan key:generate --force --no-interaction

exec "$@"
