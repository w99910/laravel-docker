#!/bin/bash

set -e

# If /app is empty (first run), copy Laravel files from template
if [ ! -f "${ROOT}/artisan" ]; then
    echo "First run detected. Copying Laravel files to ${ROOT}..."
    cp -r /laravel-template/. ${ROOT}/
    
    # Create required directories
    mkdir -p \
        ${ROOT}/storage/framework/{sessions,views,cache,testing} \
        ${ROOT}/storage/logs \
        ${ROOT}/bootstrap/cache
    
    # Create log files for supervisor
    touch ${ROOT}/storage/logs/server.log \
          ${ROOT}/storage/logs/scheduler.log \
          ${ROOT}/storage/logs/worker.log
    
    echo "Laravel initialized!"
fi

# Update Laravel .env with Docker environment variables
update_env() {
    key=$1
    value=$2
    if [ -n "$value" ]; then
        if grep -q "^${key}=" ${ROOT}/.env 2>/dev/null; then
            sed -i "s|^${key}=.*|${key}=${value}|" ${ROOT}/.env
        else
            echo "${key}=${value}" >> ${ROOT}/.env
        fi
    fi
}

echo "Configuring Laravel .env from environment..."
update_env "APP_NAME" "$APP_NAME"
update_env "APP_ENV" "$APP_ENV"
update_env "APP_DEBUG" "$APP_DEBUG"
update_env "APP_URL" "$APP_URL"
update_env "DB_CONNECTION" "$DB_CONNECTION"
update_env "DB_HOST" "$DB_HOST"
update_env "DB_PORT" "$DB_PORT"
update_env "DB_DATABASE" "$DB_DATABASE"
update_env "DB_USERNAME" "$DB_USERNAME"
update_env "DB_PASSWORD" "$DB_PASSWORD"
update_env "REDIS_HOST" "$REDIS_HOST"
update_env "REDIS_PASSWORD" "$REDIS_PASSWORD"
update_env "REDIS_PORT" "$REDIS_PORT"

# Generate app key if not set
if ! grep -q "^APP_KEY=base64:" ${ROOT}/.env 2>/dev/null; then
    php ${ROOT}/artisan key:generate --force
fi

# Fix permissions - set ownership to non-root user
echo "Setting permissions for ${USER}..."
chown -R ${USER}:www-data ${ROOT}
chmod -R 775 ${ROOT}/storage ${ROOT}/bootstrap/cache

# Fix permissions for host editing (if UID/GID provided for dev mode)
if [ -n "$HOST_UID" ] && [ -n "$HOST_GID" ]; then
    echo "Adjusting permissions for host UID:GID ${HOST_UID}:${HOST_GID}..."
    chown -R ${HOST_UID}:${HOST_GID} ${ROOT}
fi

# Drop privileges and run CMD as non-root user
echo "Starting as user: ${USER}"
exec gosu ${USER} "$@"
