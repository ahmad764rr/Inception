#!/bin/sh
# SSL Certificate Generator
# Purpose: Creates self-signed SSL certificate for local development
# Production would use Let's Encrypt or a real CA

set -e  # Exit on any error

CERT_FILE="/etc/nginx/ssl/nginx-selfsigned.crt"
KEY_FILE="/etc/nginx/ssl/nginx-selfsigned.key"

# Check if certificate already exists from previous run
# This prevents regenerating cert every time container restarts
if [ -f "$CERT_FILE" ]; then
    echo "[SSL] Certificate already exists, skipping generation"
    exit 0
fi

echo "[SSL] Generating new self-signed certificate..."

# Generate RSA private key and certificate in one command
# -x509 = create self-signed certificate (not a CSR)
# -nodes = don't encrypt the private key (no password needed)
# -days 365 = valid for 1 year
# -newkey rsa:2048 = create 2048-bit RSA key
# -subj = certificate subject info (CN must match domain name)
# 2>/dev/null = hide verbose OpenSSL output
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$KEY_FILE" \
    -out "$CERT_FILE" \
    -subj "/C=JO/ST=Amman/L=Amman/O=42Network/OU=Student/CN=ahramada.42.fr" \
    2>/dev/null

echo "[SSL] Certificate generated successfully"
echo "[SSL] Location: $CERT_FILE"
