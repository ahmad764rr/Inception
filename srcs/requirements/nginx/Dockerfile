# NGINX Dockerfile
# Uses Debian as base and installs NGINX with SSL support

# Use Debian Bullseye (penultimate stable version)
FROM debian:bullseye

# Install NGINX and OpenSSL for certificate generation
RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Copy NGINX configuration
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/default.conf /etc/nginx/sites-available/default

# Copy script to generate SSL certificates
COPY tools/setup-ssl.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup-ssl.sh

# Create directory for SSL certificates
RUN mkdir -p /etc/nginx/ssl

# Generate self-signed SSL certificate
RUN /usr/local/bin/setup-ssl.sh

# Expose HTTPS port
EXPOSE 443

# Start NGINX in the foreground (as PID 1)
# The daemon off directive keeps NGINX running in the foreground
CMD ["nginx", "-g", "daemon off;"]
