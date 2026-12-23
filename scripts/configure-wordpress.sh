#!/bin/bash

set -e

echo "======================================"
echo " WordPress Configuration"
echo "======================================"

WEB_ROOT="/var/www/wordpress"

DB_NAME="wordpress"
DB_USER="wordpress"
DB_PASSWORD="ChangeThisPassword123!"

echo "[1/5] Checking WordPress files..."

if [ ! -f "${WEB_ROOT}/wp-config-sample.php" ]; then
    echo "ERROR: WordPress files not found in ${WEB_ROOT}"
    exit 1
fi

echo "[2/5] Creating wp-config.php..."

sudo cp "${WEB_ROOT}/wp-config-sample.php" "${WEB_ROOT}/wp-config.php"

sudo sed -i "s/database_name_here/${DB_NAME}/" "${WEB_ROOT}/wp-config.php"
sudo sed -i "s/username_here/${DB_USER}/" "${WEB_ROOT}/wp-config.php"
sudo sed -i "s/password_here/${DB_PASSWORD}/" "${WEB_ROOT}/wp-config.php"

echo "[3/5] Setting database host..."

sudo sed -i "s/define( 'DB_HOST', 'localhost' );/define( 'DB_HOST', 'localhost' );/" "${WEB_ROOT}/wp-config.php"

echo "[4/5] Setting permissions..."

sudo chown -R www-data:www-data "${WEB_ROOT}"
sudo chmod 640 "${WEB_ROOT}/wp-config.php"

echo "[5/5] Testing WordPress configuration..."

sudo grep -E "DB_NAME|DB_USER|DB_HOST" "${WEB_ROOT}/wp-config.php"

echo
echo "======================================"
echo " WordPress configuration completed"
echo "======================================"
