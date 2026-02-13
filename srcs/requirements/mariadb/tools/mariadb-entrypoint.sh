#!/bin/sh
# MariaDB initialization script
# Creates database, users, and starts the server

set -e

echo "[DB] Starting MariaDB initialization..."

# Load passwords from secrets
[ ! -f /run/secrets/mysql_root_password ] && { echo "[DB] Root password not found!"; exit 1; }
[ ! -f /run/secrets/mysql_password ] && { echo "[DB] User password not found!"; exit 1; }

MYSQL_ROOT_PASSWORD=$(cat /run/secrets/mysql_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/mysql_password)

echo "[DB] Secrets loaded"

# Initialize DB on first run only (using flag file)
if [ ! -f "/var/lib/mysql/.initialized" ]; then
    echo "[DB] First run - initializing database..."
    
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql --rpm --skip-test-db
    
    # Start temp instance for setup
    echo "[DB] Starting temporary instance for configuration..."
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking --socket=/tmp/mysql_init.sock &
    TEMP_PID="$!"
    
    # Wait until it's ready
    until mysqladmin ping --socket=/tmp/mysql_init.sock --silent 2>/dev/null; do
        sleep 1
    done
    
    echo "[DB] Configuring database and users..."
    
    mysql --socket=/tmp/mysql_init.sock -u root << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQL_PASSWORD';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '$MYSQL_USER'@'%';
FLUSH PRIVILEGES;
EOF
    
    # Stop temp instance
    kill "$TEMP_PID"
    wait "$TEMP_PID" 2>/dev/null || true
    
    touch /var/lib/mysql/.initialized
    echo "[DB] Initialization complete"
else
    echo "[DB] Already initialized, skipping setup"
fi

echo "[DB] Starting MariaDB server (foreground mode)..."
echo "[DB] Database: ${MYSQL_DATABASE}, User: ${MYSQL_USER}"

exec mysqld --user=mysql --datadir=/var/lib/mysql
