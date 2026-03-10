# User Documentation

This document provides user-facing documentation for the Inception project infrastructure. It explains how end users and administrators can interact with the deployed services.

## Services Provided

The Inception infrastructure provides the following services:

### 1. WordPress Website
- **Purpose**: Content management system for creating and managing website content
- **Access**: Available via web browser at `https://ahramada.42.fr`
- **Features**: 
  - Full WordPress CMS capabilities
  - Media library for images and files
  - Post and page creation
  - Theme customization
  - Plugin support

### 2. MariaDB Database
- **Purpose**: Stores all WordPress data (posts, users, settings, etc.)
- **Access**: Internal only (not accessible from outside the Docker network)
- **Type**: Relational database management system

### 3. NGINX Web Server
- **Purpose**: Serves web content and handles HTTPS connections
- **Access**: Entry point for all web traffic on port 443
- **Security**: Configured with TLSv1.2 and TLSv1.3 for secure connections

## Getting Started

### Starting the Project

To start all services, run the following command from the project root directory:

```bash
make
```

This command will:
1. Build all Docker images (if not already built)
2. Create necessary volumes
3. Start all containers
4. Make the website available at `https://ahramada.42.fr`

The first startup may take a few minutes as WordPress is downloaded and configured.

### Stopping the Project

To stop all services without removing data:

```bash
make down
```

This stops all containers but preserves your data in the volumes.

## Accessing the Services

### Accessing the Website

1. Ensure the services are running (`make status` to check)
2. Open your web browser
3. Navigate to: `https://ahramada.42.fr`
4. Accept the security warning (self-signed certificate)
5. You should see the WordPress homepage

### Accessing the Administration Panel

1. Go to: `https://ahramada.42.fr/wp-admin`
2. Log in with admin credentials:
   - **Username**: `wpuser`
   - **Password**: `wppass123` (default - check credentials file if changed)
3. You now have access to the WordPress dashboard where you can:
   - Create and edit posts/pages
   - Manage media
   - Install themes and plugins
   - Configure site settings
   - Manage users

## Managing Credentials

### Location of Credentials

Credentials are stored in two locations:

1. **Environment file**: `srcs/.env`
   - Contains database credentials
   - Contains WordPress user information
   - Should not be committed to git

2. **Secrets directory**: `secrets/`
   - `credentials.txt` - WordPress user credentials
   - `db_password.txt` - Database user password
   - `db_root_password.txt` - Database root password
   - Files are ignored by git for security

### Default Credentials

**WordPress Admin User**:
- Username: `wpuser`
- Password: `wppass123`
- Email: `wpuser@ahramada.42.fr`

**WordPress Regular User**:
- Username: `regularuser`
- Password: `regularpass123`
- Email: `regularuser@ahramada.42.fr`

**Database**:
- User: `wpdbuser`
- Password: `userpassword123`
- Root password: `rootpassword123`

### Changing Credentials

To change credentials:

1. Stop the services: `make down`
2. Edit the `srcs/.env` file with new values
3. Update corresponding files in `secrets/` directory
4. Remove existing data: `make clean`
5. Restart with new credentials: `make`

**Important**: Changing credentials on an existing installation may require rebuilding from scratch.

## Checking Service Status

### View Running Containers

To see which containers are running:

```bash
make status
```

Expected output should show three running containers:
- `nginx`
- `wordpress`
- `mariadb`

### View Logs

To view real-time logs from all services:

```bash
make logs
```

To stop viewing logs, press `Ctrl+C`.

### Health Checks

**Check if website is accessible**:
1. Open browser to `https://ahramada.42.fr`
2. Page should load without connection errors

**Check if database is running**:
- Look for "mariadb" in `make status` output with "Up" status

**Check if WordPress is running**:
- Look for "wordpress" in `make status` output with "Up" status
- Try accessing `/wp-admin` login page

## Common Tasks

### Creating a Blog Post

1. Access the admin panel (`https://ahramada.42.fr/wp-admin`)
2. Log in with admin credentials
3. Navigate to **Posts → Add New**
4. Enter your title and content
5. Click **Publish**

### Managing Users

Administrators can add or remove users:

1. Go to **Users → All Users** in the admin panel
2. To add: Click **Add New**, fill in details, assign role
3. To remove: Select user, choose **Delete** action

### Uploading Media

1. Go to **Media → Add New**
2. Drag and drop files or click **Select Files**
3. Uploaded files are stored in the WordPress volume

### Backing Up Data

Your data is stored in:
- WordPress files: `/home/ahmad/data/wordpress`
- Database files: `/home/ahmad/data/mariadb`

To backup:
```bash
sudo tar -czf wordpress-backup-$(date +%Y%m%d).tar.gz /home/ahmad/data/wordpress
sudo tar -czf mariadb-backup-$(date +%Y%m%d).tar.gz /home/ahmad/data/mariadb
```

## Troubleshooting

### Website Not Loading

**Problem**: Cannot access `https://ahramada.42.fr`

**Solutions**:
1. Check containers are running: `make status`
2. If stopped, start them: `make up`
3. Check if domain is in `/etc/hosts`:
   ```bash
   grep ahramada.42.fr /etc/hosts
   ```
   Should show: `127.0.0.1 ahramada.42.fr`
4. Check logs: `make logs`

### SSL Certificate Warning

**Problem**: Browser shows security warning

**Solution**: This is expected with self-signed certificates. Click "Advanced" and "Proceed to site" (or similar depending on browser). This is normal for development environments.

### Cannot Log In to WordPress

**Problem**: Login credentials not working

**Solutions**:
1. Verify credentials in `secrets/credentials.txt`
2. Check `srcs/.env` file for WordPress user settings
3. Try resetting by running `make fclean` then `make` (warning: this deletes all data)

### Containers Keep Restarting

**Problem**: `make status` shows containers constantly restarting

**Solutions**:
1. Check logs: `make logs`
2. Look for error messages in the output
3. Common issues:
   - MariaDB failed to initialize (check database volume permissions)
   - WordPress can't connect to database (check network and env vars)
   - NGINX can't find certificate (rebuild images)

### Out of Disk Space

**Problem**: Containers fail to start due to disk space

**Solutions**:
1. Clean up old data: `make clean`
2. Remove unused Docker resources:
   ```bash
   docker system prune -a
   ```

## Maintenance

### Restarting Services

To restart all services:
```bash
make restart
```

Or:
```bash
make down
make up
```

### Rebuilding from Scratch

To completely rebuild (removes all data):
```bash
make fclean
make
```

**Warning**: This deletes all WordPress content, users, and database data!

### Updating Configuration

After modifying configuration files in `srcs/requirements/`:

```bash
make re
```

This rebuilds images and restarts containers.

## Security Recommendations

1. **Change default credentials** before exposing to any network
2. **Use strong passwords** (mix of letters, numbers, symbols)
3. **Limit admin access** to trusted users only
4. **Regular backups** of data directories
5. **Keep software updated** (rebuild images periodically)
6. **Use proper SSL certificates** in production (not self-signed)

## Support

For issues or questions:
1. Check logs: `make logs`
2. Review error messages carefully
3. Consult the main README.md for architecture details
4. Check DEV_DOC.md for technical information
