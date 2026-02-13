# MariaDB Dockerfile
# Uses Debian as the base image and installs MariaDB server

# Use Debian Bullseye (penultimate stable version)
FROM debian:bullseye

# Install MariaDB server and client
RUN apt-get update && apt-get install -y \
    mariadb-server \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Copy custom MariaDB configuration
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy initialization script
COPY tools/init-db.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init-db.sh

# Expose MariaDB port (used within Docker network only)
EXPOSE 3306

# Run initialization script as entrypoint
# This script will configure and start MariaDB
ENTRYPOINT ["/usr/local/bin/init-db.sh"]
