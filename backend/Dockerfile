FROM dunglas/frankenphp:1.14-php8.5

# Dev image. Source is bind-mounted over /var/www/html by docker-compose.
# Plain `frankenphp php-server` (not Octane): normal per-request PHP with opcache, proper HTTP/1.1 keep-alive framing.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip \
    && rm -rf /var/lib/apt/lists/* \
    && install-php-extensions pdo_pgsql pcntl gd exif intl zip

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY docker/php-dev.ini /usr/local/etc/php/conf.d/zz-dev.ini
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /var/www/html
# The base image checks the Caddy admin port (2019), which php-server disables.
HEALTHCHECK --interval=15s --timeout=10s --start-period=60s --retries=3 CMD curl -fsS --connect-timeout 2 --max-time 8 http://localhost:8000/up || exit 1
ENTRYPOINT ["entrypoint.sh"]
# `--listen :8000` is a bare port, so plain HTTP with no auto-HTTPS. `--access-log` writes every request to stdout.
CMD ["frankenphp", "php-server", "--root", "public/", "--listen", ":8000", "--access-log"]
