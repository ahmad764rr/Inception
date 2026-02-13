#!/bin/bash
# WordPress setup and initialization script
# Downloads WordPress, configures it, and creates users

set -e

echo "Starting WordPress setup..."

# Wait for MariaDB to be ready
echo "Waiting for MariaDB to be ready..."
until mariadb -h mariadb -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SELECT 1" >/dev/null 2>&1; do
    echo "MariaDB is not ready yet... waiting"
    sleep 3
done
echo "MariaDB is ready!"

# Change to WordPress directory
cd /var/www/html

# Download WordPress if not already present
if [ ! -f wp-config.php ]; then
    echo "WordPress not found, installing..."
    
    # Download WordPress core files using WP-CLI
    wp core download --allow-root
    
    # Create wp-config.php with database credentials
    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="mariadb:3306" \
        --allow-root
    
    # Install WordPress with admin user
    wp core install \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --allow-root
    
    # Create a second user (regular user, not admin)
    wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --role=author \
        --user_pass="$WP_USER_PASSWORD" \
        --allow-root
    
    echo "WordPress installed successfully!"
else
    echo "WordPress already installed, skipping installation"
fi

# Set proper permissions
chown -R www-data:www-data /var/www/html

# Create directory for PHP-FPM
mkdir -p /run/php

# Start PHP-FPM in the foreground (as PID 1)
echo "Starting PHP-FPM..."
exec php-fpm7.4 -F
