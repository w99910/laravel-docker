#!/bin/sh

# If /app is empty (first run), copy Laravel files from template
if [ ! -f /app/artisan ]; then
    echo "First run detected. Copying Laravel files to /app..."
    cp -r /laravel-template/. /app/
    php artisan key:generate
    echo "Laravel initialized!"
fi

# Run the CMD
exec "$@"

