# Use the official PHP 8.4 image with Apache
FROM php:8.4-apache

# Install dependencies, PHP extensions, and cron
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    unzip git curl libzip-dev libjpeg-dev libpng-dev libfreetype6-dev \
    libicu-dev libxml2-dev libpq-dev cron && \
    docker-php-ext-configure gd --with-freetype --with-jpeg && \
    docker-php-ext-install mysqli zip gd intl soap exif pgsql pdo_pgsql opcache && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Clone Moodle
RUN git clone git://git.moodle.org/moodle.git /tmp/moodle && \
    cd /tmp/moodle && \
    git fetch origin && \
    git checkout MOODLE_500_STABLE && \
    cp -rf . /var/www/html && \
    rm -rf /tmp/moodle

COPY custom-php.ini /usr/local/etc/php/conf.d/custom-php.ini

# Set PHP and OPcache settings for Moodle
RUN echo "max_input_vars=5000" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.enable=1" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.enable_cli=1" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.memory_consumption=128" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.interned_strings_buffer=8" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.max_accelerated_files=10000" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.revalidate_freq=60" >> /usr/local/etc/php/conf.d/moodle.ini && \
    echo "opcache.validate_timestamps=1" >> /usr/local/etc/php/conf.d/moodle.ini

# Create Moodle data directory
RUN mkdir -p /var/www/moodledata && chown -R www-data:www-data /var/www && chmod -R 755 /var/www

# Add cron job
RUN echo "* * * * * www-data /usr/local/bin/php /var/www/html/admin/cli/cron.php > /dev/null 2>&1" > /etc/cron.d/moodle-cron && \
    chmod 0644 /etc/cron.d/moodle-cron

# --- AWS HTTPS FIX ---
# Force Moodle to detect HTTPS automatically when behind AWS load balancer
# This modifies config-dist.php so new installations include the logic automatically
RUN sed -i "/^require_once/i \
    if (isset(\$_SERVER['HTTP_X_FORWARDED_PROTO']) && \$_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') { \n\
    \$_SERVER['HTTPS'] = 'on'; \n\
    }\n" /var/www/html/config-dist.php

# Enable Apache modules
RUN a2enmod rewrite headers

# Copy Apache vhost config
COPY moodle-apache.conf /etc/apache2/sites-available/000-default.conf

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
CMD ["apache2-foreground"]