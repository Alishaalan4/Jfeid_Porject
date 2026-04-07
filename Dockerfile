FROM php:8.3-fpm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    postgresql-client \
    libpq-dev \
    libicu-dev \
    libzip-dev \
    libonig-dev \
    zip \
 && docker-php-ext-install intl pdo pdo_pgsql mbstring zip \
 && docker-php-ext-enable intl zip \
 && rm -rf /var/lib/apt/lists/* \
 && apt-get clean

RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

WORKDIR /var/www

COPY docker/entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

COPY . /var/www

RUN mkdir -p \
    /var/www/bootstrap/cache \
    /var/www/storage/framework/views \
    /var/www/storage/framework/cache \
    /var/www/storage/framework/sessions \
    /var/www/storage/logs

RUN chown -R www-data:www-data /var/www

RUN git config --global --add safe.directory /var/www

RUN COMPOSER_MEMORY_LIMIT=-1 COMPOSER_PROCESS_TIMEOUT=2000 composer install --no-dev --optimize-autoloader

EXPOSE 9000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["php-fpm"]
