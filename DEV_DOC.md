# Developer Documentation

This document provides technical information for developers who want to understand, modify, or extend the Inception project infrastructure.

## Table of Contents

1. [Project Overview](#project-overview)
2. [Prerequisites](#prerequisites)
3. [Environment Setup](#environment-setup)
4. [Building and Launching](#building-and-launching)
5. [Container Management](#container-management)
6. [Volume Management](#volume-management)
7. [Network Configuration](#network-configuration)
8. [Service Details](#service-details)
9. [Troubleshooting](#troubleshooting)
10. [Development Workflow](#development-workflow)

## Project Overview

The Inception project creates a containerized web infrastructure with three main services:

```
┌─────────────────────────────────────────────┐
│              inception network               │
│                                              │
│  ┌─────────┐      ┌──────────┐   ┌────────┐│
│  │  nginx  │─────▶│wordpress │──▶│mariadb ││
│  │  :443   │      │  :9000   │   │ :3306  ││
│  └─────────┘      └──────────┘   └────────┘│
│       │                 │             │     │
│   Port 443         wp_data      db_data    │
└───────┼─────────────────┼─────────────┼─────┘
        │                 └─────────────┘
    Internet          /home/ahmad/data/
```

### Key Technical Decisions

- **Base Images**: Debian Bullseye (stable, well-documented)
- **Service Isolation**: Each service in its own container
- **Networking**: Custom bridge network for service discovery
- **Persistence**: Named volumes with bind mounts for direct access
- **Security**: TLS 1.2/1.3 only, no passwords in Dockerfiles
- **Process Management**: Services run as PID 1 (no shell wrappers)

## Prerequisites

### Required Software

- **Docker**: Version 20.10 or higher
  ```bash
  docker --version
  ```

- **Docker Compose**: Version 1.29 or higher
  ```bash
  docker-compose --version
  ```

- **Make**: GNU Make utility
  ```bash
  make --version
  ```

- **Git**: For version control
  ```bash
  git --version
  ```

### System Requirements

- Linux operating system (VM or native)
- Minimum 2GB RAM
- 10GB free disk space
- Sudo privileges for managing volumes

### Installing Prerequisites (Debian/Ubuntu)

```bash
# Update package list
sudo apt-get update

# Install Docker
sudo apt-get install -y docker.io

# Install Docker Compose
sudo apt-get install -y docker-compose

# Add user to docker group (avoid sudo for docker commands)
sudo usermod -aG docker $USER

# Log out and back in for group changes to take effect
```

## Environment Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd Inception
```

### 2. Configure Environment Variables

Create and configure the `.env` file:

```bash
cd srcs
cp .env.example .env  # If example exists, otherwise create manually
nano .env
```

**Required variables** in `srcs/.env`:

```bash
# Domain configuration
DOMAIN_NAME=ahramada.42.fr

# MySQL/MariaDB configuration
MYSQL_ROOT_PASSWORD=rootpassword123
MYSQL_DATABASE=wordpress
MYSQL_USER=wpdbuser
MYSQL_PASSWORD=userpassword123

# WordPress configuration
WP_TITLE=Inception Website
WP_ADMIN_USER=wpuser
WP_ADMIN_PASSWORD=wppass123
WP_ADMIN_EMAIL=wpuser@ahramada.42.fr
WP_USER=regularuser
WP_USER_EMAIL=regularuser@ahramada.42.fr
WP_USER_PASSWORD=regularpass123
```

### 3. Configure Secrets

Create secret files in `secrets/` directory:

```bash
# Database root password
echo "rootpassword123" > secrets/db_root_password.txt

# Database user password
echo "userpassword123" > secrets/db_password.txt

# WordPress credentials
cat > secrets/credentials.txt << EOF
WordPress Admin User: wpuser
WordPress Admin Password: wppass123
WordPress Regular User: regularuser
WordPress Regular Password: regularpass123
EOF
```

### 4. Configure Domain Name

Add domain to `/etc/hosts`:

```bash
sudo sh -c 'echo "127.0.0.1 ahramada.42.fr" >> /etc/hosts'
```

### 5. Create Data Directories

```bash
sudo mkdir -p /home/ahmad/data/wordpress
sudo mkdir -p /home/ahmad/data/mariadb
```

## Building and Launching

### Using Makefile (Recommended)

The Makefile provides convenient commands for all operations:

```bash
# Build images and start containers
make

# Or step by step:
make build    # Build all images
make up       # Start containers
```

### Using Docker Compose Directly

```bash
# Build images
docker-compose -f srcs/docker-compose.yml build

# Start containers
docker-compose -f srcs/docker-compose.yml up -d

# View logs
docker-compose -f srcs/docker-compose.yml logs -f
```

### Build Process Explained

When you run `make build`:

1. **MariaDB**:
   - Installs MariaDB server and client
   - Copies custom configuration (`50-server.cnf`)
   - Adds initialization script (`init-db.sh`)
   - Sets executable permissions

2. **WordPress**:
   - Installs PHP 7.4-FPM and extensions
   - Downloads WP-CLI for WordPress management
   - Copies PHP-FPM configuration
   - Adds WordPress setup script

3. **NGINX**:
   - Installs NGINX and OpenSSL
   - Copies server configuration
   - Generates self-signed SSL certificate
   - Configures for TLSv1.2/1.3

## Container Management

### Essential Docker Commands

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# View container logs
docker logs <container_name>
docker logs nginx
docker logs wordpress
docker logs mariadb

# Follow logs in real-time
docker logs -f <container_name>

# Execute command in running container
docker exec -it <container_name> <command>

# Open shell in container
docker exec -it nginx /bin/bash
docker exec -it wordpress /bin/bash
docker exec -it mariadb /bin/bash

# Inspect container details
docker inspect <container_name>

# View container resource usage
docker stats

# Restart a specific container
docker restart <container_name>

# Stop a specific container
docker stop <container_name>

# Remove a stopped container
docker rm <container_name>
```

### Container Lifecycle

Each container follows this lifecycle:

1. **Build**: Image created from Dockerfile
2. **Create**: Container created from image
3. **Start**: Container starts, runs ENTRYPOINT/CMD
4. **Run**: Container executes main process (PID 1)
5. **Stop**: Container receives SIGTERM, gracefully shuts down
6. **Remove**: Container deleted (data in volumes persists)

## Volume Management

### Understanding Volumes

The project uses **named volumes with bind mounts** pointing to host directories:

```yaml
volumes:
  wordpress_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/ahmad/data/wordpress
  
  mariadb_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/ahmad/data/mariadb
```

### Volume Commands

```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect <volume_name>
docker volume inspect srcs_wordpress_data
docker volume inspect srcs_mariadb_data

# Remove volume (container must be stopped)
docker volume rm <volume_name>

# Remove all unused volumes
docker volume prune
```

### Data Persistence

**WordPress data** (`/home/ahmad/data/wordpress`):
- WordPress core files
- Themes and plugins
- Uploaded media (wp-content/uploads)
- Configuration (wp-config.php)

**MariaDB data** (`/home/ahmad/data/mariadb`):
- Database files
- Table data
- User information
- Configuration

### Accessing Volume Data

```bash
# List WordPress files
sudo ls -la /home/ahmad/data/wordpress

# List MariaDB data
sudo ls -la /home/ahmad/data/mariadb

# Backup volumes
sudo tar -czf wordpress-backup.tar.gz /home/ahmad/data/wordpress
sudo tar -czf mariadb-backup.tar.gz /home/ahmad/data/mariadb

# Restore volumes
sudo tar -xzf wordpress-backup.tar.gz -C /
sudo tar -xzf mariadb-backup.tar.gz -C /
```

## Network Configuration

### Custom Bridge Network

The `inception` network is a bridge network that:
- Isolates containers from other Docker networks
- Provides automatic DNS resolution between containers
- Allows communication via service names

```bash
# Inspect network
docker network inspect srcs_inception

# Test connectivity between containers
docker exec -it wordpress ping mariadb
docker exec -it nginx ping wordpress
```

### Port Mapping

Only NGINX exposes ports to the host:

```yaml
ports:
  - "443:443"  # Host port 443 → Container port 443
```

Internal communication uses exposed ports (not published):

- MariaDB: port 3306 (accessible only within Docker network)
- WordPress: port 9000 (PHP-FPM, accessible only within Docker network)
- NGINX: port 443 (accessible from host)

### Testing Network Connectivity

```bash
# From host: test NGINX
curl -k https://localhost:443

# From NGINX container: test WordPress
docker exec nginx curl wordpress:9000

# From WordPress container: test MariaDB
docker exec wordpress mariadb -h mariadb -u wpdbuser -p -e "SHOW DATABASES;"
```

## Service Details

### NGINX Service

**Purpose**: Reverse proxy and SSL/TLS termination

**Key Files**:
- `srcs/requirements/nginx/Dockerfile` - Image definition
- `srcs/requirements/nginx/conf/nginx.conf` - Main NGINX config
- `srcs/requirements/nginx/conf/default.conf` - Server block config
- `srcs/requirements/nginx/tools/setup-ssl.sh` - SSL certificate generation

**Process**: NGINX runs as PID 1 with `daemon off` directive

**SSL/TLS Configuration**:
```nginx
ssl_protocols TLSv1.2 TLSv1.3;  # Only TLS 1.2 and 1.3
ssl_ciphers HIGH:!aNULL:!MD5;   # Strong ciphers only
```

**FastCGI Configuration**:
```nginx
fastcgi_pass wordpress:9000;  # Forward PHP to WordPress container
```

**Testing**:
```bash
# Check NGINX configuration
docker exec nginx nginx -t

# Reload NGINX
docker exec nginx nginx -s reload

# Check TLS version
openssl s_client -connect localhost:443 -tls1_2
openssl s_client -connect localhost:443 -tls1_3
```

### WordPress Service

**Purpose**: PHP-FPM service for WordPress

**Key Files**:
- `srcs/requirements/wordpress/Dockerfile` - Image definition
- `srcs/requirements/wordpress/conf/www.conf` - PHP-FPM pool config
- `srcs/requirements/wordpress/tools/setup-wordpress.sh` - WordPress installation script

**Process**: PHP-FPM runs as PID 1 with `-F` (foreground) flag

**WordPress Installation**:
The setup script:
1. Waits for MariaDB to be ready
2. Downloads WordPress core using WP-CLI
3. Creates wp-config.php with database credentials
4. Installs WordPress with admin user
5. Creates a second regular user

**WP-CLI Usage**:
```bash
# Execute WP-CLI commands
docker exec wordpress wp --allow-root plugin list
docker exec wordpress wp --allow-root theme list
docker exec wordpress wp --allow-root user list
docker exec wordpress wp --allow-root post list
```

**Testing**:
```bash
# Check PHP-FPM status
docker exec wordpress ps aux | grep php-fpm

# Test WordPress installation
docker exec wordpress wp --allow-root core is-installed
```

### MariaDB Service

**Purpose**: Database server for WordPress

**Key Files**:
- `srcs/requirements/mariadb/Dockerfile` - Image definition
- `srcs/requirements/mariadb/conf/50-server.cnf` - MariaDB config
- `srcs/requirements/mariadb/tools/init-db.sh` - Database initialization

**Process**: MariaDB runs as PID 1 (`mysqld` without daemon wrapper)

**Initialization**:
The init script:
1. Starts MariaDB temporarily
2. Sets root password
3. Creates database
4. Creates user with privileges
5. Restarts in foreground mode

**Database Access**:
```bash
# Access MySQL shell
docker exec -it mariadb mariadb -u root -p

# Execute SQL query
docker exec mariadb mariadb -u wpdbuser -p wordpress -e "SHOW TABLES;"

# Dump database
docker exec mariadb mysqldump -u root -p wordpress > backup.sql

# Import database
docker exec -i mariadb mariadb -u root -p wordpress < backup.sql
```

**Testing**:
```bash
# Check if database server is running
docker exec mariadb mysqladmin -u root -p ping

# List databases
docker exec mariadb mariadb -u root -p -e "SHOW DATABASES;"
```

## Troubleshooting

### Build Failures

**Issue**: Docker image fails to build

**Solutions**:
```bash
# Clean build cache
docker builder prune -a

# Build with no cache
docker-compose -f srcs/docker-compose.yml build --no-cache

# Check Dockerfile syntax
docker-compose -f srcs/docker-compose.yml config
```

### Container Crashes

**Issue**: Container starts then immediately exits

**Debug steps**:
```bash
# Check container status
docker ps -a

# View container logs
docker logs <container_name>

# Check exit code
docker inspect <container_name> | grep ExitCode

# Run container interactively
docker run -it <image_name> /bin/bash
```

### Network Issues

**Issue**: Containers can't communicate

**Debug steps**:
```bash
# Check network exists
docker network ls | grep inception

# Inspect network
docker network inspect srcs_inception

# Check container network attachment
docker inspect nginx | grep -A 10 Networks

# Test DNS resolution
docker exec wordpress nslookup mariadb
docker exec wordpress ping -c 3 mariadb
```

### Volume Issues

**Issue**: Data not persisting or permission errors

**Solutions**:
```bash
# Check volume mounts
docker inspect wordpress | grep -A 10 Mounts

# Fix permissions
sudo chown -R www-data:www-data /home/ahmad/data/wordpress
sudo chown -R mysql:mysql /home/ahmad/data/mariadb

# Or reset volumes
make fclean
make
```

### SSL/TLS Issues

**Issue**: Browser rejects certificate or shows protocol errors

**Debug steps**:
```bash
# Check certificate validity
docker exec nginx openssl x509 -in /etc/nginx/ssl/nginx.crt -text -noout

# Test TLS versions
openssl s_client -connect localhost:443 -tls1_2
openssl s_client -connect localhost:443 -tls1_3
openssl s_client -connect localhost:443 -tls1_1  # Should fail

# Regenerate certificate
docker exec nginx /usr/local/bin/setup-ssl.sh
docker restart nginx
```

## Development Workflow

### Making Changes

1. **Modify configuration files** in `srcs/requirements/`
2. **Rebuild affected service**:
   ```bash
   docker-compose -f srcs/docker-compose.yml build <service>
   ```
3. **Restart service**:
   ```bash
   docker-compose -f srcs/docker-compose.yml up -d <service>
   ```

### Testing Changes

```bash
# Test individually
docker-compose -f srcs/docker-compose.yml build nginx
docker-compose -f srcs/docker-compose.yml up -d nginx

# Check logs
docker logs -f nginx

# Test in browser
curl -k https://ahramada.42.fr
```

### Debugging

**Enable verbose logging**:
```bash
# NGINX debug mode
docker exec nginx nginx -g "daemon off; error_log /var/log/nginx/error.log debug;"

# MariaDB query log
docker exec mariadb mariadb -u root -p -e "SET GLOBAL general_log = 'ON';"

# WordPress debug mode
# Add to wp-config.php:
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
```

### Clean Slate Development

```bash
# Complete cleanup and rebuild
make fclean  # Remove everything
make         # Rebuild from scratch
```

## Best Practices

1. **Always test after changes**: Don't assume configuration is correct
2. **Use .dockerignore**: Exclude unnecessary files from build context
3. **Keep secrets out of git**: Use `.gitignore` for `.env` and `secrets/`
4. **Document changes**: Update comments in configuration files
5. **Version control**: Commit working configurations before experimenting
6. **Check logs regularly**: Monitor for warnings and errors
7. **Use health checks**: Verify services are actually working, not just running

## Additional Resources

- [Dockerfile Reference](https://docs.docker.com/engine/reference/builder/)
- [Docker Compose File Reference](https://docs.docker.com/compose/compose-file/)
- [NGINX Beginner's Guide](http://nginx.org/en/docs/beginners_guide.html)
- [PHP-FPM Configuration](https://www.php.net/manual/en/install.fpm.configuration.php)
- [WP-CLI Commands](https://developer.wordpress.org/cli/commands/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
