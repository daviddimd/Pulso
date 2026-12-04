# syntax=docker/dockerfile:1

FROM node:24-slim AS web-builder
WORKDIR /src/apps/web
COPY apps/web/package.json apps/web/package-lock.json ./
RUN npm ci
COPY apps/web ./
RUN npx tsc -b && npx vite build

FROM php:8.4-apache AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        libfreetype6-dev \
        libicu-dev \
        libjpeg62-turbo-dev \
        libpng-dev \
        unzip \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" gd intl mysqli \
    && a2enmod rewrite headers remoteip \
    && rm -rf /var/lib/apt/lists/*

RUN php -r 'foreach (["intl","mbstring","mysqli","openssl","curl","gd"] as $ext) { if (!extension_loaded($ext)) { fwrite(STDERR, "Falta extensión PHP: $ext\n"); exit(1); } } if (!defined("PASSWORD_ARGON2ID")) { fwrite(STDERR, "Falta soporte Argon2id\n"); exit(1); }'

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY docker/pulso.ini /usr/local/etc/php/conf.d/99-pulso.ini
COPY docker/apache-pulso.conf /etc/apache2/sites-available/pulso.conf.template

WORKDIR /var/www/html/apps/api-php
COPY apps/api-php/composer.json apps/api-php/composer.lock ./
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader --no-scripts

COPY apps/api-php ./
RUN composer dump-autoload --no-dev --optimize --no-scripts
COPY --from=web-builder /src/apps/web/dist/ ./public/

RUN mkdir -p writable/cache writable/logs writable/session writable/uploads \
    && chown -R www-data:www-data writable

COPY docker/entrypoint.sh /usr/local/bin/pulso-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/pulso-entrypoint.sh \
    && chmod +x /usr/local/bin/pulso-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/pulso-entrypoint.sh"]
CMD ["apache2-foreground"]
