#!/bin/bash
# SSL certificate generation script
# Creates a self-signed certificate for NGINX

set -e

echo "Generating SSL certificate..."

# Generate self-signed SSL certificate
# Valid for 365 days
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/nginx.key \
    -out /etc/nginx/ssl/nginx.crt \
    -subj "/C=MA/ST=Khouribga/L=Khouribga/O=42/OU=42/CN=ahmad.42.fr"

echo "SSL certificate generated successfully"
