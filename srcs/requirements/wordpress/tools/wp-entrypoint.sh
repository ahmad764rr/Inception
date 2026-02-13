#!/bin/sh


set -e

echo "[WP] Starting initialization..."


MYSQL_PASSWORD=$(cat /run/secrets/mysql_password 2>/dev/null || { echo "[WP] Error: mysql_password not found"; exit 1; })
WORDPRESS_ADMIN_PASSWORD=$(cat /run/secrets/wordpress_admin_password 2>/dev/null || { echo "[WP] Error: wordpress_admin_password not found"; exit 1; })
WORDPRESS_USER_PASSWORD=$(cat /run/secrets/wordpress_user_password 2>/dev/null || { echo "[WP] Error: wordpress_user_password not found"; exit 1; })


[ -z "$MYSQL_PASSWORD" ] && { echo "[WP] DB password is empty!"; exit 1; }
[ -z "$WORDPRESS_ADMIN_PASSWORD" ] && { echo "[WP] Admin password is empty!"; exit 1; }
[ -z "$WORDPRESS_USER_PASSWORD" ] && { echo "[WP] User password is empty!"; exit 1; }

echo "[WP] All secrets loaded OK"


echo "[WP] Waiting for database..."
retries=0
max_retries=30

until mysqladmin ping -h"mariadb" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
    retries=$((retries + 1))
    [ $retries -ge $max_retries ] && { echo "[WP] DB timeout!"; exit 1; }
    echo "  Attempt $retries/$max_retries..."
    sleep 2
done

echo "[WP] Database is up!"

cd /var/www/html


if [ ! -f "wp-load.php" ]; then
    echo "[WP] Downloading core files..."
    wp core download --allow-root || { echo "[WP] Download failed!"; exit 1; }
    echo "[WP] Download complete"
else
    echo "[WP] Core files already exist"
fi


if [ ! -f "wp-config.php" ]; then
    echo "[WP] Creating wp-config.php..."
    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="$WORDPRESS_DB_HOST" \
        --allow-root \
        --skip-check || { echo "[WP] Config creation failed!"; exit 1; }
    echo "[WP] Config created"
else
    echo "[WP] Config already exists"
fi


if ! wp core is-installed --allow-root 2>/dev/null; then
    echo "[WP] Installing WordPress..."
    
    wp core install \
        --url="${WORDPRESS_URL:-ahramada.42.fr}" \
        --title="${WORDPRESS_TITLE:-Inception}" \
        --admin_user="${WORDPRESS_ADMIN_USER:-themodeer}" \
        --admin_password="$WORDPRESS_ADMIN_PASSWORD" \
        --admin_email="${WORDPRESS_ADMIN_EMAIL:-admin@example.com}" \
        --allow-root \
        --skip-email || { echo "[WP] Installation failed!"; exit 1; }
    
    echo "[WP] Installed successfully"
    

    echo "[WP] Creating author user..."
    wp user create \
        "${WORDPRESS_USER:-cashier}" \
        "${WORDPRESS_USER_EMAIL:-user@example.com}" \
        --role=author \
        --user_pass="$WORDPRESS_USER_PASSWORD" \
        --allow-root 2>/dev/null || echo "[WP] Author user might already exist"
    
    echo "[WP] Users created"
else
    echo "[WP] Already installed"
    

    if wp user get "${WORDPRESS_ADMIN_USER:-themodeer}" --allow-root >/dev/null 2>&1; then
        wp user update "${WORDPRESS_ADMIN_USER:-themodeer}" \
            --user_pass="$WORDPRESS_ADMIN_PASSWORD" \
            --allow-root 2>/dev/null
    fi
fi


chown -R www-data:www-data /var/www/html


mkdir -p /run/php

echo "[WP] Ready to serve at https://${WORDPRESS_URL:-ahramada.42.fr}/wp-admin"
echo "[WP] Starting PHP-FPM..."
exec /usr/sbin/php-fpm7.4 -F
