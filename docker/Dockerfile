ARG COMPOSER_VERSION=latest
ARG PHP_VERSION=8.4
ARG NODE_VERSION=v24.12.0
ARG TZ=UTC

# Stage 1: Build Laravel project with Vue starter kit
FROM composer:${COMPOSER_VERSION} AS vendor

# Install Node.js (Alpine-based image)
RUN apk add --no-cache nodejs npm

WORKDIR /tmp

# Install Laravel installer and create project with Vue starter kit
RUN composer global require laravel/installer \
    && /tmp/vendor/bin/laravel new myapp --vue --no-interaction

WORKDIR /tmp/myapp

# Build frontend assets
RUN npm install && npm run build

# Move to /app
RUN mkdir -p /app && cp -r /tmp/myapp/. /app/

# Stage 2: Runtime
FROM php:${PHP_VERSION}-cli-bookworm

ARG NODE_VERSION
ARG TZ

ENV ROOT=/app
ENV USER=saitama
ENV TZ=${TZ}

USER root

RUN apt-get update; \
    apt-get upgrade -yqq; \
    apt-get install -yqq --no-install-recommends --show-progress \
    apt-utils \
    curl \
    wget \
    nano \
    ca-certificates \
    supervisor \
    libsodium-dev \
    gnupg2 \
    git \
    build-essential \
    gosu

RUN apt-get -y autoremove \
    && apt-get clean \
    && docker-php-source delete \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* \
    && rm /var/log/lastlog /var/log/faillog

RUN echo ${TZ} > /etc/timezone

# Install PHP extensions
RUN curl -fsSL https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions -o /usr/local/bin/install-php-extensions \
    && chmod +x /usr/local/bin/install-php-extensions

RUN install-php-extensions mbstring mysqli pdo pdo_mysql \
    zip curl redis bcmath swoole xml gd pcntl sockets \
    imagick/imagick@master ffi protobuf opentelemetry

COPY ./docker/php.ini /usr/local/etc/php/conf.d/custom-php.ini

# Install supercronic for cron jobs
RUN wget -q "https://github.com/aptible/supercronic/releases/download/v0.2.29/supercronic-linux-amd64" \
    -O /usr/bin/supercronic \
    && chmod +x /usr/bin/supercronic \
    && mkdir -p /etc/supercronic \
    && echo "*/1 * * * * php ${ROOT}/artisan schedule:run --verbose --no-interaction" > /etc/supercronic/laravel

# Create non-root user
RUN groupadd --force -g 1000 ${USER} && \
    useradd -ms /bin/bash --no-user-group --no-log-init -g www-data -u 1000 ${USER}

# Setup directories and permissions
RUN mkdir -p /var/log/supervisor /var/run ${ROOT} /laravel-template \
    && touch /var/log/supervisor/supervisord.log /var/run/supervisord.pid \
    && chown -R ${USER}:www-data /var/log/supervisor /var/run/supervisord.pid ${ROOT}

# Copy Laravel template from vendor stage
COPY --from=vendor /app /laravel-template
RUN chown -R ${USER}:www-data /laravel-template

# Copy composer from vendor stage
COPY --chown=${USER}:www-data --from=vendor /usr/bin/composer /usr/bin/composer

# Install Node.js via NVM (as non-root user)
USER ${USER}
WORKDIR /home/${USER}

ENV NVM_DIR=/home/${USER}/.nvm
ENV NODE_VERSION=${NODE_VERSION}

RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash \
    && . ${NVM_DIR}/nvm.sh \
    && nvm install ${NODE_VERSION} \
    && nvm use ${NODE_VERSION} \
    && nvm alias default ${NODE_VERSION}

# Switch back to root for entrypoint setup
USER root
WORKDIR ${ROOT}

# Copy supervisor config
COPY ./docker/supervisor.conf /etc/supervisor/conf.d/supervisor.conf

# Copy entrypoint script
COPY ./docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8000

ENTRYPOINT ["/entrypoint.sh"]
CMD ["supervisord", "-c", "/etc/supervisor/conf.d/supervisor.conf"]
