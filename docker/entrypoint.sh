#!/bin/sh
set -e

# Ensure writable storage for sessions/cache/logs (Render disk is mounted at runtime)
mkdir -p /var/www/storage \
    /var/www/storage/framework/views \
    /var/www/storage/framework/cache \
    /var/www/storage/framework/sessions \
    /var/www/storage/logs \
    /var/www/bootstrap/cache
chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

# Clear stale Laravel caches that may survive in Docker volumes.
php artisan optimize:clear >/dev/null 2>&1 || true

# For local Docker, wait for Postgres and apply migrations automatically.
if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
    until php artisan migrate --force; do
        echo "Waiting for the database before running migrations..."
        sleep 3
    done
fi

exec "$@"
