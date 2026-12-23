#!/bin/bash

set -e

echo "======================================"
echo " WordPress Database Setup"
echo "======================================"

DB_NAME="wordpress"
DB_USER="wordpress"
DB_PASSWORD="ChangeThisPassword123!"

echo "[1/4] Installing MariaDB..."

sudo apt update
sudo apt install -y mariadb-server

echo "[2/4] Starting MariaDB..."

sudo systemctl enable --now mariadb

echo "[3/4] Creating WordPress database and user..."

sudo mysql <<EOF

CREATE DATABASE IF NOT EXISTS ${DB_NAME}
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

ALTER USER '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.*
TO '${DB_USER}'@'localhost';

FLUSH PRIVILEGES;

EOF

echo "[4/4] Verifying database..."

sudo mysql -e "SHOW DATABASES;" | grep "${DB_NAME}"

echo
echo "======================================"
echo " Database setup completed"
echo "======================================"
echo "Database: ${DB_NAME}"
echo "User:     ${DB_USER}"
echo "======================================"
