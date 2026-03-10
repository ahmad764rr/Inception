# Inception

*This project has been created as part of the 42 curriculum by ahmad.*

## Description

Inception is a system administration project that focuses on containerization using Docker. The goal is to set up a small infrastructure composed of different services following specific rules and best practices. This project provides hands-on experience with Docker, docker-compose, networking, and the deployment of a complete web stack.

The infrastructure consists of:
- **NGINX**: Web server configured with TLSv1.2/TLSv1.3 for secure HTTPS connections
- **WordPress**: Content management system with PHP-FPM for dynamic content
- **MariaDB**: Relational database for WordPress data storage

All services run in isolated Docker containers, communicate through a custom Docker network, and use named volumes for persistent data storage.

### Project Goals

- Learn Docker containerization and orchestration
- Understand service isolation and inter-container communication
- Practice secure configuration (TLS, environment variables, secrets)
- Implement persistent data storage with Docker volumes
- Configure a production-like web stack

## Instructions

### Prerequisites

- A Linux virtual machine or system
- Docker and Docker Compose installed
- Sudo privileges for volume management

### Installation and Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd Inception
   ```

2. **Configure the domain name**:
   Add the following line to your `/etc/hosts` file:
   ```
   127.0.0.1 ahramada.42.fr
   ```

3. **Create data directories**:
   ```bash
   sudo mkdir -p /home/ahmad/data/wordpress
   sudo mkdir -p /home/ahmad/data/mariadb
   ```

4. **Build and start the infrastructure**:
   ```bash
   make
   ```

5. **Access the website**:
   Open your browser and navigate to:
   ```
   https://ahramada.42.fr
   ```
   Note: You'll need to accept the self-signed certificate warning.

### Available Commands

- `make` or `make all` - Build and start all containers
- `make build` - Build Docker images
- `make up` - Start containers
- `make down` - Stop containers
- `make clean` - Stop containers and remove volumes
- `make fclean` - Complete cleanup (containers, volumes, images, data)
- `make re` - Rebuild everything from scratch
- `make status` - Show container status
- `make logs` - View container logs

## Resources

### Documentation

- [Docker Official Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [NGINX Documentation](https://nginx.org/en/docs/)
- [WordPress Documentation](https://wordpress.org/support/)
- [MariaDB Documentation](https://mariadb.com/kb/en/)
- [PHP-FPM Configuration](https://www.php.net/manual/en/install.fpm.configuration.php)

### Tutorials and Articles

- [Docker for Beginners](https://docker-curriculum.com/)
- [Understanding Docker Networking](https://docs.docker.com/network/)
- [NGINX as a Reverse Proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy/)
- [Securing NGINX with SSL/TLS](https://nginx.org/en/docs/http/configuring_https_servers.html)

### AI Usage

AI tools (ChatGPT, GitHub Copilot) were used in this project for:

1. **Documentation**: Generating clear comments and explanations in configuration files
2. **Debugging**: Understanding Docker networking issues and container communication
3. **Configuration Templates**: Getting baseline configurations for NGINX, PHP-FPM, and MariaDB
4. **Best Practices**: Learning about security practices, such as proper secret management and TLS configuration
5. **Script Optimization**: Improving bash scripts for WordPress and MariaDB initialization

All AI-generated content was reviewed, tested, and modified to ensure it meets the project requirements and my complete understanding.

## Project Design

### Docker Architecture

This project uses Docker to create an isolated, reproducible environment for running a web application stack. Each service runs in its own container, providing:

- **Isolation**: Services cannot interfere with each other
- **Portability**: The entire stack can be moved between machines
- **Scalability**: Services can be scaled independently
- **Version Control**: Infrastructure is defined as code

### Virtual Machines vs Docker

| Aspect | Virtual Machines | Docker Containers |
|--------|-----------------|-------------------|
| **Size** | GBs (full OS) | MBs (shared kernel) |
| **Startup** | Minutes | Seconds |
| **Performance** | Overhead from hypervisor | Near-native performance |
| **Isolation** | Complete OS isolation | Process-level isolation |
| **Use Case** | Full system emulation | Application deployment |

**In this project**: Docker is preferred because we only need to isolate applications, not entire operating systems. This makes containers lighter, faster, and more efficient.

### Secrets vs Environment Variables

| Aspect | Secrets | Environment Variables |
|--------|---------|----------------------|
| **Security** | Encrypted, access-controlled | Plain text, visible in process list |
| **Storage** | Separate, secure location | In memory, configuration files |
| **Rotation** | Can be rotated without rebuild | Requires container restart |
| **Best For** | Passwords, API keys, certificates | Non-sensitive configuration |

**In this project**: We use environment variables from a `.env` file for basic configuration and store sensitive data in the `secrets/` directory (git-ignored) for better security.

### Docker Network vs Host Network

| Aspect | Docker Network (Bridge) | Host Network |
|--------|------------------------|--------------|
| **Isolation** | Containers have isolated network | Containers share host network |
| **Port Conflicts** | No conflicts between containers | Potential port conflicts |
| **Security** | Better isolation | Less secure |
| **Performance** | Slight overhead | No overhead |
| **DNS** | Automatic service discovery | Manual configuration |

**In this project**: We use a custom bridge network (`inception`) to allow containers to communicate by service name (e.g., `wordpress` can reach `mariadb:3306`) while maintaining isolation from the host.

### Docker Volumes vs Bind Mounts

| Aspect | Named Volumes | Bind Mounts |
|--------|--------------|-------------|
| **Management** | Managed by Docker | Direct filesystem access |
| **Portability** | Portable across systems | Path-dependent |
| **Permissions** | Docker handles permissions | Can have permission issues |
| **Performance** | Optimized by Docker | Native filesystem performance |
| **Backup** | Via Docker commands | Direct file access |

**In this project**: We use named volumes with bind mount drivers pointing to `/home/ahmad/data`. This combines Docker's volume management with direct access to data on the host filesystem, making backups easier while maintaining the Docker volume interface.

### Services Architecture

```
┌─────────────────────────────────────────────────┐
│                   Host Machine                   │
│                                                  │
│  ┌────────────────────────────────────────────┐ │
│  │          Docker Network (inception)         │ │
│  │                                             │ │
│  │  ┌──────────┐    ┌───────────┐   ┌──────┐ │ │
│  │  │  NGINX   │───▶│ WordPress │──▶│ Maria│ │ │
│  │  │  :443    │    │   :9000   │   │ DB   │ │ │
│  │  │  (TLS)   │    │ (PHP-FPM) │   │:3306 │ │ │
│  │  └──────────┘    └───────────┘   └──────┘ │ │
│  │       │                │             │     │ │
│  └───────┼────────────────┼─────────────┼─────┘ │
│          │                │             │       │
│      Port 443        WordPress Vol   MariaDB Vol│
│          │              /data/wordpress  /data/mariadb
└──────────┼──────────────────────────────────────┘
           │
        Internet
```

1. **NGINX** receives HTTPS requests on port 443 (only exposed port)
2. **NGINX** forwards PHP requests to **WordPress** container via FastCGI on port 9000
3. **WordPress** queries **MariaDB** for data on port 3306
4. Data persists in named volumes mapped to host directories

## Credentials

Default credentials (for testing only):

- **WordPress Admin**: 
  - Username: `wpuser`
  - Password: `wppass123`
  
- **WordPress User**:
  - Username: `regularuser`
  - Password: `regularpass123`

- **Database**:
  - User: `wpdbuser`
  - Password: `userpassword123`

**Important**: Change these credentials in the `.env` and `secrets/` files before deploying to production!

## Troubleshooting

- **Cannot connect to https://ahramada.42.fr**: Check that you've added the domain to `/etc/hosts`
- **Certificate warnings**: This is expected with self-signed certificates; accept the warning in your browser
- **Containers won't start**: Check logs with `make logs`
- **Permission denied on volumes**: Ensure `/home/ahmad/data` directories exist and have proper permissions

## License

This is an educational project for 42 School.
