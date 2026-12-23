#!/bin/bash

set -e

echo "======================================"
echo " Apache WordPress Virtual Host Setup"
echo "======================================"

WEB_ROOT="/var/www/wordpress"
DOMAIN="www.mywebsite.com"
APACHE_CONF="/etc/apache2/sites-available/wordpress.conf"

echo "[1/6] Creating WordPress web root..."

sudo mkdir -p "${WEB_ROOT}"

echo "[2/6] Setting ownership..."

sudo chown -R www-data:www-data "${WEB_ROOT}"
sudo chmod -R 755 "${WEB_ROOT}"

echo "[3/6] Creating Apache VirtualHost..."

sudo tee "${APACHE_CONF}" > /dev/null <<EOF
<VirtualHost *:80>

    ServerName ${DOMAIN}
    ServerAlias www.${DOMAIN}

    DocumentRoot ${WEB_ROOT}

    <Directory ${WEB_ROOT}>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    <FilesMatch \.php$>
        SetHandler "proxy:unix:/run/php/php-fpm.sock|fcgi://localhost/"
    </FilesMatch>

    ErrorLog \${APACHE_LOG_DIR}/wordpress_error.log
    CustomLog \${APACHE_LOG_DIR}/wordpress_access.log combined

</VirtualHost>
EOF

echo "[4/6] Enabling Apache modules..."

sudo a2enmod rewrite
sudo a2enmod proxy
sudo a2enmod proxy_fcgi
sudo a2enmod setenvif

echo "[5/6] Enabling WordPress site..."

sudo a2ensite wordpress.conf
sudo a2dissite 000-default.conf || true

echo "[6/6] Testing Apache configuration..."

sudo apache2ctl configtest

sudo systemctl reload apache2

echo
echo "======================================"
echo " Apache WordPress setup completed"
echo "======================================"

sudo systemctl is-active apache2
