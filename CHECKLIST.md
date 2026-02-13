# **************************************************************************** #
#                    INCEPTION PROJECT - FINAL CHECKLIST                       #
# **************************************************************************** #
# This checklist verifies that all mandatory requirements are met
# Review before final submission and defense
# **************************************************************************** #

## ✅ MANDATORY REQUIREMENTS CHECKLIST

### 1. INFRASTRUCTURE SETUP
- [x] Project runs in a Virtual Machine (Linux)
- [x] All configuration files in `srcs/` folder
- [x] Makefile at root directory
- [x] Docker Compose used for orchestration
- [x] Own Dockerfiles for each service (no pulling from DockerHub)

### 2. SERVICES CONFIGURATION

#### NGINX Container
- [x] Dockerfile built from Debian 11 (penultimate stable)
- [x] NGINX with TLSv1.2 and TLSv1.3 ONLY
- [x] Self-signed SSL certificate generated
- [x] Port 443 ONLY exposed to host (HTTPS only)
- [x] No infinite loops or hacky patches (tail -f, sleep infinity, etc.)
- [x] Runs as PID 1 properly (daemon off mode)
- [x] No passwords in Dockerfile
- [x] Restart policy configured (unless-stopped)

#### WordPress Container
- [x] Dockerfile built from Debian 11
- [x] WordPress + PHP-FPM (NO NGINX in this container)
- [x] Port 9000 exposed internally only (not to host)
- [x] No infinite loops or hacky patches
- [x] Runs as PID 1 properly (PHP-FPM foreground mode)
- [x] No passwords in Dockerfile
- [x] Restart policy configured (unless-stopped)
- [x] WP-CLI installed for automation
- [x] TWO users created (1 admin + 1 regular)
- [x] Admin username does NOT contain "admin" or "administrator"

#### MariaDB Container
- [x] Dockerfile built from Debian 11
- [x] MariaDB server ONLY (NO NGINX in this container)
- [x] Port 3306 exposed internally only (not to host)
- [x] No infinite loops or hacky patches
- [x] Runs as PID 1 properly (mysqld foreground mode)
- [x] No passwords in Dockerfile
- [x] Restart policy configured (unless-stopped)
- [x] Database and user created automatically

### 3. VOLUMES CONFIGURATION
- [x] Named volume for WordPress database (mariadb_data)
- [x] Named volume for WordPress files (wordpress_data)
- [x] Both volumes bind to `/home/ahmad/data/` on host
- [x] Using named volumes (NOT direct bind mounts)
- [x] Volumes persist data correctly

### 4. NETWORK CONFIGURATION
- [x] Custom Docker network created (inception_network)
- [x] Bridge network driver used
- [x] Network line present in docker-compose.yml
- [x] NO use of network: host
- [x] NO use of --link or links:
- [x] Containers can communicate via service names

### 5. SECURITY & CREDENTIALS
- [x] Docker secrets used for passwords (mysql_root_password, mysql_password, etc.)
- [x] NO passwords in Dockerfiles
- [x] NO passwords in docker-compose.yml directly
- [x] .env file for non-sensitive config
- [x] secrets/ directory for sensitive data
- [x] .gitignore configured to exclude secrets and .env

### 6. DOMAIN CONFIGURATION
- [x] Domain name: ahmad.42.fr
- [x] Domain points to local IP (127.0.0.1 in /etc/hosts)
- [x] WordPress URL configured correctly
- [x] NGINX server_name matches domain

### 7. IMAGE NAMING
- [x] mariadb:inception
- [x] wordpress:inception
- [x] nginx:inception
- [x] NO use of "latest" tag

### 8. HEALTH CHECKS
- [x] MariaDB health check configured
- [x] WordPress health check configured
- [x] NGINX health check configured
- [x] Proper dependency chains (depends_on with conditions)

### 9. DOCUMENTATION
- [x] README.md at root (with required sections)
- [x] USER_DOC.md at root
- [x] DEV_DOC.md at root
- [x] All documentation in English
- [x] AI usage documented in README

## 📋 PRE-LAUNCH CHECKLIST

Before running `make`, ensure:

1. **Domain Configuration**
   ```bash
   sudo sh -c 'echo "127.0.0.1 ahmad.42.fr" >> /etc/hosts'
   ```

2. **Data Directories Created**
   ```bash
   sudo mkdir -p /home/ahmad/data/{mariadb,wordpress}
   ```

3. **Environment Variables Set**
   - Check `srcs/.env` file exists
   - Verify all variables are set correctly

4. **Secrets Files Present**
   - `secrets/db_root_password.txt`
   - `secrets/db_password.txt`
   - `secrets/wp_admin_password.txt`
   - `secrets/wp_user_password.txt`

## 🚀 LAUNCH COMMANDS

```bash
# Build and start
make

# Check status
make status

# View logs
make logs

# Access website
# Open browser to: https://ahmad.42.fr
# Admin panel: https://ahmad.42.fr/wp-admin
```

## 🧪 TESTING CHECKLIST

### Test 1: Build Success
```bash
make build
# Should build all 3 images without errors
```

### Test 2: Container Startup
```bash
make up
docker ps
# Should show 3 running containers: nginx, wordpress, mariadb
```

### Test 3: Health Checks
```bash
docker inspect mariadb | grep Health -A 10
docker inspect wordpress | grep Health -A 10
docker inspect nginx | grep Health -A 10
# All should show "healthy" status after start_period
```

### Test 4: Network Connectivity
```bash
# Test WordPress can reach MariaDB
docker exec wordpress mysqladmin ping -h mariadb -u wp_user -p

# Test NGINX can reach WordPress
docker exec nginx curl -f http://wordpress:9000
```

### Test 5: Volume Persistence
```bash
# Check data directories
ls -la /home/ahmad/data/mariadb
ls -la /home/ahmad/data/wordpress
# Should contain database and WordPress files
```

### Test 6: HTTPS Access
```bash
# Test TLS versions
openssl s_client -connect localhost:443 -tls1_2
openssl s_client -connect localhost:443 -tls1_3
openssl s_client -connect localhost:443 -tls1_1  # Should FAIL

# Access website
curl -k https://ahmad.42.fr
# Should return WordPress homepage HTML
```

### Test 7: WordPress Installation
```bash
# Check WordPress users
docker exec wordpress wp user list --allow-root
# Should show 2 users: themodeer (admin) and cashier (author)
```

### Test 8: Container Restart
```bash
# Stop a container
docker stop mariadb

# Wait a few seconds, it should auto-restart
docker ps | grep mariadb
# Should show running again
```

### Test 9: Data Persistence
```bash
# Stop all containers
make down

# Start again
make up

# WordPress should still be installed (no re-installation)
docker logs wordpress | grep "already installed"
```

### Test 10: Clean Rebuild
```bash
# Complete cleanup
make fclean

# Rebuild from scratch
make

# Should work perfectly
```

## ⚠️ COMMON ISSUES & FIXES

### Issue: "bind: address already in use"
```bash
# Check what's using port 443
sudo lsof -i :443
# Kill the process or stop other web servers
```

### Issue: Permission denied on volumes
```bash
# Fix permissions
sudo chown -R $USER:$USER /home/ahmad/data
sudo chmod -R 755 /home/ahmad/data
```

### Issue: Cannot connect to https://ahmad.42.fr
```bash
# Verify domain in /etc/hosts
grep ahmad.42.fr /etc/hosts
# Should show: 127.0.0.1 ahmad.42.fr
```

### Issue: MariaDB won't start
```bash
# Check logs
docker logs mariadb

# Common fix: clear data and restart
make fclean
make
```

### Issue: WordPress shows database connection error
```bash
# Verify MariaDB is healthy
docker inspect mariadb | grep Health

# Check WordPress can ping MariaDB
docker exec wordpress mysqladmin ping -h mariadb -u wp_user -p
```

## 📊 DEFENSE PREPARATION

### Questions You Should Be Able to Answer:

1. **Why use Docker instead of VMs?**
   - Lightweight, faster startup, shared kernel, better resource utilization

2. **What is PID 1 and why is it important?**
   - The main process Docker monitors; if it dies, container stops
   - Must handle signals properly (SIGTERM for graceful shutdown)

3. **Why TLSv1.2 and TLSv1.3 only?**
   - Security - older versions have vulnerabilities
   - Modern best practice

4. **Why use Docker secrets instead of environment variables?**
   - Secrets are encrypted, mounted as files, not visible in `docker inspect`
   - Better security for sensitive data

5. **Explain the network setup**
   - Custom bridge network allows containers to resolve each other by name
   - Isolation from host network
   - Only NGINX exposes port to host

6. **How do volumes work?**
   - Named volumes managed by Docker
   - Bind mount to host directory for easy access
   - Data persists even when containers are removed

7. **What happens when MariaDB crashes?**
   - Docker restarts it automatically (restart: unless-stopped)
   - Health check monitors status
   - WordPress waits until it's healthy

8. **Can you modify a configuration and rebuild?**
   ```bash
   # Yes, easily:
   make re  # Rebuilds and restarts everything
   ```

## ✅ FINAL VERIFICATION

Before submission, run this final check:

```bash
# 1. Clean slate
make fclean

# 2. Build and start
make

# 3. Wait 60 seconds for everything to initialize

# 4. Check all healthy
docker ps
# Should show all 3 containers running

# 5. Access website
curl -k https://ahmad.42.fr | grep -i wordpress
# Should return HTML with "wordpress" in it

# 6. Check admin login works
# Open browser: https://ahmad.42.fr/wp-admin
# Login with: themodeer / (password from secret file)

# 7. Verify 2 users exist
docker exec wordpress wp user list --allow-root
# Should show themodeer and cashier
```

If all checks pass, your project is **bulletproof** and ready for evaluation! 🎉

## 🎯 MANDATORY VS BONUS

**Current Status: MANDATORY ONLY**
- ✅ NGINX (TLS 1.2/1.3)
- ✅ WordPress + PHP-FPM
- ✅ MariaDB
- ✅ 2 volumes
- ✅ Custom network
- ✅ Docker secrets
- ✅ Health checks
- ✅ Proper documentation


This ensures you pass the mandatory requirements with **100% confidence**.
