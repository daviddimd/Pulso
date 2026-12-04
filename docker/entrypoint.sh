#!/bin/sh
set -eu

PORT="${PORT:-8080}"

printf 'Listen %s\n' "$PORT" > /etc/apache2/ports.conf
sed "s/__PORT__/${PORT}/g" /etc/apache2/sites-available/pulso.conf.template \
    > /etc/apache2/sites-available/000-default.conf

if [ -z "${app_baseURL:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
    BASE_URL="${RENDER_EXTERNAL_URL%/}/"
    export app_baseURL="$BASE_URL"
    if [ -z "${FRONTEND_URL:-}" ]; then
        export FRONTEND_URL="$BASE_URL"
    fi
fi

API_DIR="/var/www/html/apps/api-php"
mkdir -p \
    "$API_DIR/writable/cache" \
    "$API_DIR/writable/logs" \
    "$API_DIR/writable/session" \
    "$API_DIR/writable/uploads"

if [ "${PULSO_SKIP_MIGRATE:-0}" != "1" ] && [ -n "${database_default_hostname:-}" ]; then
    echo "[pulso] Ejecutando migraciones de base de datos..."
    (cd "$API_DIR" && php spark migrate)
    echo "[pulso] Verificando estado de configuración inicial (/configurar)..."
    (cd "$API_DIR" && php spark pulso:codigo-configuracion)
fi

chown -R www-data:www-data "$API_DIR/writable"

exec "$@"
