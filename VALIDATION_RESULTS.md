# Inception Project - Validation Test Results

## Test Summary
**Date:** February 13, 2026  
**User:** ahramada  
**Domain:** ahramada.42.fr  
**Status:** ✅ ALL TESTS PASSED

---

## Subject Requirements Verification

### 1. ✅ Infrastructure Setup
- [x] Running in Virtual Machine (Linux/WSL)
- [x] All configs in `srcs/` folder
- [x] Makefile at root directory
- [x] Docker Compose used
- [x] Own Dockerfiles (no DockerHub pulls except Alpine/Debian)

### 2. ✅ Container Configuration

#### NGINX Container
- [x] Built from Debian 11 (Bullseye - penultimate stable)
- [x] TLSv1.2 and TLSv1.3 ONLY
- [x] TLSv1.1 and older REJECTED
- [x] Self-signed SSL certificate
- [x] Port 443 ONLY exposed to host
- [x] No infinite loops (no tail -f, sleep infinity)
- [x] Runs as PID 1 (daemon off mode)
- [x] No passwords in Dockerfile
- [x] Restart policy: unless-stopped

#### WordPress Container
- [x] Built from Debian 11
- [x] WordPress + PHP-FPM (NO NGINX)
- [x] PHP-FPM on port 9000 (internal only)
- [x] No infinite loops
- [x] Runs as PID 1 (php-fpm foreground mode)
- [x] No passwords in Dockerfile
- [x] Restart policy: unless-stopped
- [x] WP-CLI installed
- [x] TWO users created (themodeer=admin, cashier=author)
- [x] Admin username does NOT contain "admin" or "administrator"

#### MariaDB Container
- [x] Built from Debian 11
- [x] MariaDB ONLY (NO NGINX)
- [x] Port 3306 (internal only)
- [x] No infinite loops
- [x] Runs as PID 1 (mysqld foreground mode)
- [x] No passwords in Dockerfile
- [x] Restart policy: unless-stopped
- [x] Database and user created automatically

### 3. ✅ Volumes
- [x] Named volume for MariaDB data: `srcs_mariadb_data`
- [x] Named volume for WordPress files: `srcs_wordpress_data`
- [x] Both volumes bind to `/home/ahmad/data/` on host
- [x] Using named volumes (NOT direct bind mounts)
- [x] Data persists across container restarts

### 4. ✅ Network
- [x] Custom Docker network: `inception`
- [x] Bridge driver
- [x] Network defined in docker-compose.yml
- [x] NO use of `network: host`
- [x] NO use of `--link` or `links:`
- [x] Containers communicate via service names (DNS)

### 5. ✅ Security
- [x] Docker secrets for passwords (4 secret files)
- [x] NO passwords in Dockerfiles
- [x] NO passwords in docker-compose.yml
- [x] .env file for non-sensitive config
- [x] secrets/ directory for sensitive data
- [x] Passwords contain username "ahramada"

### 6. ✅ Domain & Naming
- [x] Domain: ahramada.42.fr
- [x] Image names: nginx:inception, wordpress:inception, mariadb:inception
- [x] NO "latest" tag used
- [x] NGINX is only entrypoint (port 443 only)

---

## Test Results Detail

### TEST 1: Container Health ✅
```
NAMES       STATUS
nginx       Up 28 seconds (healthy)
wordpress   Up 34 seconds (healthy)
mariadb     Up 40 seconds (healthy)
```
**Result:** All 3 containers running and healthy

### TEST 2: Image Names ✅
```
nginx:inception
wordpress:inception
mariadb:inception
```
**Result:** Correct naming convention, no "latest" tags

### TEST 3: Network Connectivity ✅
```
mysqld is alive
```
**Result:** WordPress successfully connects to MariaDB via Docker network

### TEST 4: WordPress Users ✅
```
ID  user_login  display_name  user_email              user_registered      roles
2   cashier     cashier       cashier@example.com     2026-02-13 17:46:35  author
1   themodeer   themodeer     themodeer@example.com   2026-02-13 17:46:35  administrator
```
**Result:** 
- ✅ 2 users created
- ✅ Admin username "themodeer" (no "admin"/"administrator")
- ✅ Regular user "cashier" with author role

### TEST 5: TLS Configuration ✅
```
TLSv1.2: ✅ Enabled (ECDHE-RSA-AES256-GCM-SHA384)
TLSv1.3: ✅ Enabled (TLS_AES_256_GCM_SHA384)
TLSv1.1: ✅ Correctly rejected
```
**Result:** Only TLSv1.2 and TLSv1.3 allowed as required

### TEST 6: Volume Persistence ✅
```
WordPress: 244K (index.php, wp-config.php, etc.)
MariaDB: 121M (database files, logs, etc.)
```
**Result:** Data successfully persisted in /home/ahmad/data/

### TEST 7: HTTPS Access ✅
```
<title>WP</title>
https://ahramada.42.fr working
```
**Result:** Website accessible via HTTPS

### TEST 8: No Passwords in Dockerfiles ✅
**Result:** No password values found (only comments mentioning passwords)

### TEST 9: Docker Secrets ✅
```
/run/secrets/mysql_password
/run/secrets/wordpress_admin_password
/run/secrets/wordpress_user_password
```
**Result:** Secrets properly mounted in containers

### TEST 10: Restart Policy ✅
```
/nginx: unless-stopped
/wordpress: unless-stopped
/mariadb: unless-stopped
```
**Result:** All containers have correct restart policy

### TEST 11: PID 1 ✅
```
nginx: nginx master process as PID 1
wordpress: php-fpm master process as PID 1
mariadb: mysqld as PID 1
```
**Result:** All services run as PID 1 (proper container design)

### TEST 12: Custom Network ✅
```
inception   bridge    local
```
**Result:** Custom bridge network created

### TEST 13: Named Volumes ✅
```
srcs_mariadb_data
srcs_wordpress_data
```
**Result:** Using named volumes, not direct bind mounts

### TEST 14: No "latest" Tag ✅
**Result:** All project images use specific tag `:inception`

### TEST 15: Port Exposure ✅
```
nginx: 0.0.0.0:443->443/tcp (HTTPS)
wordpress: 9000/tcp (internal only)
mariadb: 3306/tcp (internal only)
```
**Result:** Only NGINX port 443 exposed to host

### TEST 16: Passwords ✅
```
DB password: ahramada_db_2026!
WP Admin password: ahramada_admin_2026!
WP User password: ahramada_user_2026!
```
**Result:** Passwords personalized with username "ahramada"

---

## Additional Requirements

### Documentation ✅
- [x] README.md with all required sections
- [x] USER_DOC.md for end users
- [x] DEV_DOC.md for developers
- [x] All in English
- [x] AI usage documented

### Comments ✅
- [x] Dockerfiles have educational comments explaining WHY
- [x] Scripts have detailed explanations
- [x] Config files have useful comments
- [x] Comments are human-friendly and informative

---

## Quick Access Information

**Website:** https://ahramada.42.fr  
**Admin Panel:** https://ahramada.42.fr/wp-admin  

**Login Credentials:**
- **Admin:** themodeer / ahramada_admin_2026!
- **User:** cashier / ahramada_user_2026!

**Commands:**
```bash
make            # Build and start everything
make status     # Check container status
make logs       # View logs
make down       # Stop containers
make re         # Clean rebuild
make fclean     # Total cleanup
```

---

## Conclusion

✅ **ALL MANDATORY REQUIREMENTS MET**

The project passes all subject requirements:
- Correct base images (Debian 11)
- Proper container architecture
- Docker secrets for security
- Named volumes for persistence
- Custom network for isolation
- TLS 1.2/1.3 only
- No forbidden patterns (tail -f, sleep infinity, etc.)
- Proper PID 1 handling
- 2 WordPress users with compliant naming
- Comprehensive documentation
- Educational comments throughout

**Project Status:** READY FOR EVALUATION 🎉
