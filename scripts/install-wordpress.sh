#!/bin/bash

set -e

echo "======================================"
echo " WordPress Installation"
echo "======================================"

WEB_ROOT="/var/www/wordpress"
WORDPRESS_URL="https://wordpress.org/latest.tar.gz"
TEMP_DIR="/tmp/wordpress"

echo "[1/5] Downloading WordPress..."

sudo rm -rf "${TEMP_DIR}"
sudo mkdir -p "${TEMP_DIR}"

sudo wget -q "${WORDPRESS_URL}" -O "${TEMP_DIR}/wordpress.tar.gz"

echo "[2/5] Extracting WordPress..."

sudo tar -xzf "${TEMP_DIR}/wordpress.tar.gz" -C "${TEMP_DIR}"

echo "[3/5] Installing WordPress files..."

sudo mkdir -p "${WEB_ROOT}"
sudo cp -r "${TEMP_DIR}/wordpress/"* "${WEB_ROOT}/"

echo "[4/5] Setting permissions..."

sudo chown -R www-data:www-data "${WEB_ROOT}"
sudo find "${WEB_ROOT}" -type d -exec chmod 755 {} \;
sudo find "${WEB_ROOT}" -type f -exec chmod 644 {} \;

echo "[5/5] Cleaning temporary files..."

sudo rm -rf "${TEMP_DIR}"

echo
echo "======================================"
echo " WordPress installation completed"
echo "======================================"

echo "WordPress location:"
echo "${WEB_ROOT}"

sudo ls -la "${WEB_ROOT}"
