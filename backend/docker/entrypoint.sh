#!/bin/sh
# Makes a fresh clone runnable with `docker compose up -d`: no manual .env / composer / key steps.
set -e

[ -f .env ] || cp .env.example .env
# Process timeout off: unzip on a Windows bind mount can exceed composer's default 300 s on a fresh clone.
[ -f vendor/autoload.php ] || COMPOSER_PROCESS_TIMEOUT=0 composer install --no-interaction --prefer-dist
grep -q '^APP_KEY=.\+' .env || php artisan key:generate --force --no-interaction

exec "$@"
