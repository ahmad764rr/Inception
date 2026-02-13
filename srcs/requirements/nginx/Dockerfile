# NGINX Web Server Container
# Purpose: Acts as reverse proxy and SSL termination point
# This is the ONLY container exposed to the host (port 443)
# Uses Debian 11 (Bullseye) - penultimate stable as per subject requirements

FROM debian:11

# Install NGINX web server and OpenSSL for certificate generation
# --no-install-recommends keeps image size smaller by avoiding suggested packages
# Clean apt lists after install to reduce image size
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Create directories for SSL certificates and site configurations
RUN mkdir -p /etc/nginx/ssl /etc/nginx/conf.d

# Copy our custom NGINX configurations
# nginx.conf = main server config
# default.conf = site-specific config with TLS settings
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/default.conf /etc/nginx/conf.d/default.conf

# Copy helper scripts
# setup-ssl.sh = generates self-signed certificate
# nginx-entrypoint.sh = initializes and starts NGINX
COPY tools/setup-ssl.sh /usr/local/bin/setup-ssl.sh
COPY tools/nginx-entrypoint.sh /usr/local/bin/nginx-entrypoint.sh

# Make scripts executable
RUN chmod +x /usr/local/bin/setup-ssl.sh /usr/local/bin/nginx-entrypoint.sh

# Expose port 443 (HTTPS) - this is the only port published to host
# Port 80 (HTTP) is intentionally NOT exposed per subject requirements
EXPOSE 443

# Run entrypoint script as PID 1
# This ensures proper signal handling and container lifecycle management
ENTRYPOINT ["/usr/local/bin/nginx-entrypoint.sh"]

