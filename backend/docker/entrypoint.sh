#!/bin/sh
# Makes a fresh clone runnable with `docker compose up -d`: no manual .env / composer / key steps.
set -e

[ -f .env ] || cp .env.example .env
[ -f vendor/autoload.php ] || composer install --no-interaction --prefer-dist
grep -q '^APP_KEY=.\+' .env || php artisan key:generate --force --no-interaction

exec "$@"
