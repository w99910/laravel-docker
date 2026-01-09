ARG COMPOSER_VERSION=latest
ARG PHP_VERSION=8.4

# Stage 1: Build Laravel project
FROM composer:${COMPOSER_VERSION} AS vendor

WORKDIR /app
RUN composer create-project laravel/laravel . --no-interaction --prefer-dist

# Stage 2: Runtime with entrypoint that copies files if needed
FROM php:${PHP_VERSION}-cli-bookworm

WORKDIR /app

# Store the built Laravel app in /laravel-template
COPY --from=vendor /app /laravel-template

# Copy entrypoint script
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
