#!/bin/sh
# NGINX Startup Script
# Purpose: Initializes NGINX web server with SSL/TLS support
# This script runs as PID 1 in the container

set -e  # Exit immediately if any command fails

echo "[NGINX] Initializing web server..."

# Step 1: Generate SSL certificate if this is first run
# The setup-ssl.sh script will check if cert exists and skip if already created
/usr/local/bin/setup-ssl.sh

# Step 2: Test NGINX configuration before starting
# This prevents the container from starting with a broken config
# Better to fail fast than run with errors
echo "[NGINX] Testing configuration..."
if ! nginx -t; then
    echo "[NGINX] Configuration test failed!"
    exit 1
fi

echo "[NGINX] Configuration looks good"
echo "[NGINX] Starting server on port 443 (HTTPS only)..."

# Step 3: Start NGINX in foreground mode
# 'daemon off' keeps NGINX running as PID 1
# This is REQUIRED for Docker - if PID 1 dies, container stops
# exec replaces the shell with nginx process for proper signal handling
exec nginx -g 'daemon off;'
