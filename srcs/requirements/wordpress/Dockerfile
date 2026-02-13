# WordPress Dockerfile
# Uses Debian and installs PHP-FPM with WordPress

# Use Debian Bullseye (penultimate stable version)
FROM debian:bullseye

# Install PHP-FPM and required PHP extensions for WordPress
RUN apt-get update && apt-get install -y \
    php7.4-fpm \
    php7.4-mysql \
    php7.4-curl \
    php7.4-gd \
    php7.4-intl \
    php7.4-mbstring \
    php7.4-soap \
    php7.4-xml \
    php7.4-xmlrpc \
    php7.4-zip \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Download and install WP-CLI (WordPress Command Line Interface)
# This tool helps automate WordPress installation and configuration
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

# Copy PHP-FPM configuration
COPY conf/www.conf /etc/php/7.4/fpm/pool.d/www.conf

# Copy WordPress initialization script
COPY tools/setup-wordpress.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup-wordpress.sh

# Create directory for WordPress files
RUN mkdir -p /var/www/html && \
    chown -R www-data:www-data /var/www/html

# Expose PHP-FPM port
EXPOSE 9000

# Set working directory
WORKDIR /var/www/html

# Run WordPress setup script as entrypoint
ENTRYPOINT ["/usr/local/bin/setup-wordpress.sh"]
