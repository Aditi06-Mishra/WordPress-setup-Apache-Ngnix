#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "======================================"
echo " Apache + WordPress Complete Setup"
echo "======================================"

echo
echo "[1/4] Installing Apache and PHP..."
sudo bash "${SCRIPT_DIR}/install-apache.sh"

echo
echo "[2/4] Installing WordPress..."
sudo bash "${SCRIPT_DIR}/install-wordpress.sh"

echo
echo "[3/4] Setting up WordPress database..."
sudo bash "${SCRIPT_DIR}/setup-wordpress-database.sh"

echo
echo "[4/4] Configuring WordPress..."
sudo bash "${SCRIPT_DIR}/configure-wordpress.sh"

echo
echo "Configuring Apache VirtualHost..."
sudo bash "${SCRIPT_DIR}/configure-apache-vhost.sh"

echo
echo "======================================"
echo " Apache + WordPress setup completed"
echo "======================================"

echo
echo "Apache status:"
sudo systemctl is-active apache2

echo
echo "WordPress directory:"
sudo ls -ld /var/www/wordpress
