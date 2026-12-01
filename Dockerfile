# ==========================================
# Ultra-Lightweight PHP 8.4 Alpine Image
# (Pre-compiled binaries: zero C++ compilation, aman untuk VPS RAM 1GB)
# ==========================================
FROM alpine:3.21

# Install pre-compiled PHP 8.4 & extensions (tanpa kompilasi GCC & tanpa Node/Vite)
RUN apk add --no-cache \
    ca-certificates \
    curl \
    git \
    zip \
    unzip \
    icu-data-full \
    php84 \
    php84-bcmath \
    php84-ctype \
    php84-curl \
    php84-dom \
    php84-exif \
    php84-fileinfo \
    php84-gd \
    php84-iconv \
    php84-intl \
    php84-mbstring \
    php84-mysqli \
    php84-opcache \
    php84-openssl \
    php84-pcntl \
    php84-pdo \
    php84-pdo_mysql \
    php84-pdo_sqlite \
    php84-phar \
    php84-posix \
    php84-session \
    php84-simplexml \
    php84-sqlite3 \
    php84-tokenizer \
    php84-xml \
    php84-xmlreader \
    php84-xmlwriter \
    php84-zip \
    && ln -sf /usr/bin/php84 /usr/bin/php

# Configure PHP limits & memory (termasuk untuk Composer)
RUN echo "upload_max_filesize=20M" > /etc/php84/conf.d/99-custom.ini \
    && echo "post_max_size=25M" >> /etc/php84/conf.d/99-custom.ini \
    && echo "memory_limit=256M" >> /etc/php84/conf.d/99-custom.ini

# Install Composer langsung tanpa menarik Docker image composer tambahan
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Set working directory
WORKDIR /app

# Copy composer files and install PHP dependencies
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-scripts --no-interaction --prefer-dist --ignore-platform-reqs

# Copy application code
COPY . .

# Run composer scripts
RUN composer dump-autoload --optimize

# Ensure storage directories exist and set permissions
RUN mkdir -p storage/app/public storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

# Expose port
EXPOSE 80

# Start command
CMD php wait-for-db.php && php artisan migrate --force && php artisan db:seed --force && php artisan storage:link --force && php artisan serve --host=0.0.0.0 --port=80
