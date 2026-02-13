# WordPress + PHP-FPM Container
# Purpose: Runs WordPress CMS with PHP-FPM processor
# NO NGINX here - NGINX runs in separate container
# Uses Debian 11 (Bullseye) - penultimate stable as per subject requirements

FROM debian:11

# Install PHP-FPM and all WordPress dependencies
# php-fpm = FastCGI Process Manager for PHP
# php-mysql = needed to connect to MariaDB
# php-curl, php-gd, etc. = WordPress requirements
# mariadb-client = needed to test database connectivity
RUN apt-get update && apt-get install -y --no-install-recommends \
    php php-fpm php-cli php-mysql php-curl php-gd php-mbstring \
    php-xml php-zip php-intl php-bcmath php-opcache \
    curl wget ca-certificates \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Install WP-CLI (WordPress Command Line Interface)
# This allows us to automate WordPress installation and configuration
# We download it, make it executable, and move it to system path
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Create required directories
# /var/www/html = WordPress root directory
# /run/php = PHP-FPM runtime directory
# Set proper ownership and permissions
RUN mkdir -p /var/www/html /run/php \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html /run/php

# Configure PHP-FPM to listen on TCP port 9000 instead of Unix socket
# This is REQUIRED because NGINX runs in a different container
# Unix sockets don't work across containers, TCP does
# We use sed to modify the PHP-FPM pool configuration
RUN sed -i 's/listen = \/run\/php\/php.*\.sock/listen = 0.0.0.0:9000/' /etc/php/*/fpm/pool.d/www.conf \
    && sed -i 's/;listen.owner = www-data/listen.owner = www-data/' /etc/php/*/fpm/pool.d/www.conf \
    && sed -i 's/;listen.group = www-data/listen.group = www-data/' /etc/php/*/fpm/pool.d/www.conf \
    && sed -i 's/;listen.mode = 0660/listen.mode = 0660/' /etc/php/*/fpm/pool.d/www.conf \
    && sed -i 's/;clear_env = no/clear_env = no/' /etc/php/*/fpm/pool.d/www.conf

# Set WordPress directory as working directory
WORKDIR /var/www/html

# Copy entrypoint script that will:
# 1. Download WordPress core files
# 2. Configure database connection
# 3. Install WordPress
# 4. Create users
# 5. Start PHP-FPM
COPY tools/wp-entrypoint.sh /usr/local/bin/wp-entrypoint.sh
RUN chmod +x /usr/local/bin/wp-entrypoint.sh

# Expose port 9000 (PHP-FPM FastCGI)
# This is only exposed to other containers, NOT to the host
EXPOSE 9000

# Run entrypoint script as PID 1
ENTRYPOINT ["/usr/local/bin/wp-entrypoint.sh"]

