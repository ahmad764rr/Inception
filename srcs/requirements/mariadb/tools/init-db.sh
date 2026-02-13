#!/bin/bash
# MariaDB initialization script
# This script initializes the database, creates users, and starts MariaDB

set -e

# Start MariaDB in the background to perform initial setup
echo "Starting MariaDB for initial setup..."
mysqld --user=mysql --datadir=/var/lib/mysql &
pid="$!"

# Wait for MariaDB to start
echo "Waiting for MariaDB to start..."
for i in {30..0}; do
    if mysqladmin ping &>/dev/null; then
        break
    fi
    echo "MariaDB is starting... $i seconds left"
    sleep 1
done

if [ "$i" = 0 ]; then
    echo "MariaDB failed to start"
    exit 1
fi

echo "MariaDB started successfully"

# Check if database already exists
if [ ! -d "/var/lib/mysql/$MYSQL_DATABASE" ]; then
    echo "Creating database and users..."
    
    # Create database and users using environment variables
    mysql -u root << EOF
-- Set root password
ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';

-- Create database
CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;

-- Create user with access from any host
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQL_PASSWORD';

-- Grant all privileges on the database to the user
GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%';

-- Apply changes
FLUSH PRIVILEGES;
EOF
    
    echo "Database and users created successfully"
else
    echo "Database already exists, skipping initialization"
fi

# Stop the background MariaDB instance
echo "Stopping temporary MariaDB instance..."
mysqladmin -u root -p"$MYSQL_ROOT_PASSWORD" shutdown

# Wait for MariaDB to fully stop
wait "$pid"

# Start MariaDB in the foreground (as PID 1)
# This ensures the container keeps running
echo "Starting MariaDB in foreground..."
exec mysqld --user=mysql --datadir=/var/lib/mysql
