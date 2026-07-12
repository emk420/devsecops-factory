FROM wordpress:latest

ENV WORDPRESS_DB_HOST=db:3306
ENV WORDPRESS_DB_USER=wp_user
ENV WORDPRESS_DB_PASSWORD=StrongPassword123
ENV WORDPRESS_DB_NAME=wordpress_db

COPY config/php.ini /usr/local/etc/php/conf.d/custom.ini
COPY config/wp-config.php /var/www/html/wp-config.php

RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install gd \
    && docker-php-ext-install mysqli pdo_mysql

# Fix PCRE JIT error (prevents 500 Internal Server Error)
RUN echo "pcre.jit=0" >> /usr/local/etc/php/conf.d/pcre.ini

COPY plugins/ /var/www/html/wp-content/plugins/
COPY themes/ /var/www/html/wp-content/themes/

RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

EXPOSE 80:80

CMD ["apache2-foreground"]
