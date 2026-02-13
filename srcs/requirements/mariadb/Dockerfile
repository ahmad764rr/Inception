# MariaDB Database Container
# Purpose: Stores WordPress database (posts, users, settings, etc.)
# NO NGINX here - database only as per subject requirements
# Uses Debian 11 (Bullseye) - penultimate stable version

FROM debian:11

# Install MariaDB server and client
# mariadb-server = the actual database server
# mariadb-client = tools like mysqladmin for health checks
# Clean up apt lists to keep image size down
# Create runtime and data directories with proper ownership
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        mariadb-server \
        mariadb-client \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/mysqld /var/lib/mysql \
    && chown -R mysql:mysql /var/run/mysqld /var/lib/mysql \
    && chmod 755 /var/run/mysqld /var/lib/mysql

# Copy custom MariaDB configuration
# This config makes MariaDB listen on all interfaces (0.0.0.0)
# instead of just localhost, so WordPress container can connect
COPY configs/mariadb.conf /etc/mysql/mariadb.conf.d/50-server.cnf
RUN chmod 644 /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy initialization script
# This script will:
# 1. Read passwords from Docker secrets
# 2. Initialize database on first run
# 3. Create WordPress database and user
# 4. Start MariaDB server
COPY tools/mariadb-entrypoint.sh /usr/local/bin/mariadb-entrypoint.sh
RUN chmod +x /usr/local/bin/mariadb-entrypoint.sh

# Expose port 3306 (MySQL/MariaDB default port)
# This is only exposed to other containers, NOT to the host
EXPOSE 3306

# Run entrypoint script as PID 1
ENTRYPOINT ["/usr/local/bin/mariadb-entrypoint.sh"]

