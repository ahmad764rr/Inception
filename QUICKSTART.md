# INCEPTION - QUICK START GUIDE

## 🚀 Setup (Do This Once)

1. **Add domain to /etc/hosts:**
   ```bash
   sudo sh -c 'echo "127.0.0.1 ahmad.42.fr" >> /etc/hosts'
   ```

2. **Create data directories:**
   ```bash
   sudo mkdir -p /home/ahmad/data/{mariadb,wordpress}
   ```

3. **Verify secrets exist:**
   ```bash
   ls -la secrets/
   # Should show:
   # - db_root_password.txt
   # - db_password.txt
   # - wp_admin_password.txt
   # - wp_user_password.txt
   ```

## 🏗️ Build and Run

```bash
# Build and start everything
make

# This will:
# - Build all 3 Docker images
# - Create volumes
# - Start all containers
# - Initialize WordPress

# First run takes 2-3 minutes
```

## 🔍 Check Status

```bash
# View running containers
make status
# OR
docker ps

# View logs (real-time)
make logs

# View logs for specific service
docker logs nginx
docker logs wordpress
docker logs mariadb
```

## 🌐 Access Website

1. Open browser to: **https://ahmad.42.fr**
2. Accept the security warning (self-signed certificate)
3. You should see WordPress homepage

### Admin Panel

- URL: **https://ahmad.42.fr/wp-admin**
- Username: **themodeer**
- Password: (check `secrets/wp_admin_password.txt`)

## 🛑 Stop/Restart

```bash
# Stop containers (keeps data)
make down

# Restart containers
make up

# Full restart
make restart
```

## 🧹 Cleanup

```bash
# Remove volumes only
make clean

# Remove everything (containers, volumes, images, data)
make fclean

# Rebuild from scratch
make re
```

## ✅ Verify Everything Works

```bash
# 1. All containers running
docker ps
# Should show 3 containers: nginx, wordpress, mariadb

# 2. Website accessible
curl -k https://ahmad.42.fr
# Should return HTML

# 3. Admin login works
# Open https://ahmad.42.fr/wp-admin in browser

# 4. Check WordPress users
docker exec wordpress wp user list --allow-root
# Should show: themodeer (admin) and cashier (author)

# 5. Check TLS version
openssl s_client -connect localhost:443 -tls1_2 | grep "Protocol"
# Should show TLSv1.2 or TLSv1.3
```

## 🐛 Troubleshooting

### Website not loading?
```bash
# Check if containers are running
docker ps

# Check logs for errors
make logs

# Verify domain in /etc/hosts
grep ahmad.42.fr /etc/hosts
```

### "Address already in use"?
```bash
# Something else is using port 443
sudo lsof -i :443

# Stop it and try again
make down
make up
```

### Database connection error?
```bash
# Wait a bit longer (MariaDB takes time to initialize)
# Check if MariaDB is healthy
docker inspect mariadb | grep -A 5 Health

# If still failing, rebuild
make fclean
make
```

### Permission denied on volumes?
```bash
sudo chown -R $USER:$USER /home/ahmad/data
make down
make up
```

## 📁 Project Structure

```
Inception/
├── Makefile                    # Build automation
├── README.md                   # Main documentation
├── USER_DOC.md                 # User guide
├── DEV_DOC.md                  # Developer guide
├── CHECKLIST.md                # Verification checklist
├── QUICKSTART.md               # This file
├── secrets/                    # Passwords (git-ignored)
│   ├── db_root_password.txt
│   ├── db_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── .env                    # Environment variables
    ├── docker-compose.yml      # Docker orchestration
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── configs/mariadb.conf
        │   └── tools/mariadb-entrypoint.sh
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf
        │   ├── conf/default.conf
        │   └── tools/nginx-entrypoint.sh
        │       └── setup-ssl.sh
        └── wordpress/
            ├── Dockerfile
            ├── conf/www.conf
            └── tools/wp-entrypoint.sh
```

## 🎯 Common Commands

```bash
make                # Build and start
make build          # Build images only
make up             # Start containers
make down           # Stop containers
make clean          # Stop and remove volumes
make fclean         # Complete cleanup
make re             # Rebuild from scratch
make status         # Show container status
make logs           # Show logs
```

## 📊 Default Credentials

**WordPress Admin:**
- Username: themodeer
- Password: (see `secrets/wp_admin_password.txt`)

**WordPress User:**
- Username: cashier
- Password: (see `secrets/wp_user_password.txt`)

**Database:**
- User: wp_user
- Password: (see `secrets/db_password.txt`)
- Root Password: (see `secrets/db_root_password.txt`)

---

**Need help?** Check:
1. [CHECKLIST.md](CHECKLIST.md) - Full verification checklist
2. [USER_DOC.md](USER_DOC.md) - Complete user documentation
3. [DEV_DOC.md](DEV_DOC.md) - Technical documentation
4. Container logs: `docker logs <container_name>`
