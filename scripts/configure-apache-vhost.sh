#!/bin/bash

set -e

echo "======================================"
echo " Apache WordPress VirtualHost Setup"
echo "======================================"

WEB_ROOT="/var/www/wordpress"
APACHE_CONF="/etc/apache2/sites-available/wordpress.conf"

PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
PHP_FPM_SOCKET="/run/php/php${PHP_VERSION}-fpm.sock"

echo "PHP-FPM socket: ${PHP_FPM_SOCKET}"

echo "[1/5] Creating Apache VirtualHost..."

sudo tee "${APACHE_CONF}" > /dev/null <<EOF

<VirtualHost *:80>

    ServerName localhost

    DocumentRoot ${WEB_ROOT}

    <Directory ${WEB_ROOT}>

        Options FollowSymLinks

        AllowOverride All

        Require all granted

    </Directory>

    <FilesMatch "\.php$">

        SetHandler "proxy:unix:${PHP_FPM_SOCKET}|fcgi://localhost/"

    </FilesMatch>

    ErrorLog \${APACHE_LOG_DIR}/wordpress_error.log

    CustomLog \${APACHE_LOG_DIR}/wordpress_access.log combined

</VirtualHost>

EOF

echo "[2/5] Enabling Apache modules..."

sudo a2enmod proxy
sudo a2enmod proxy_fcgi
sudo a2enmod setenvif
sudo a2enmod rewrite
sudo a2enmod headers

echo "[3/5] Enabling WordPress site..."

sudo a2ensite wordpress.conf
sudo a2dissite 000-default.conf || true

echo "[4/5] Testing Apache configuration..."

sudo apache2ctl configtest

echo "[5/5] Reloading Apache..."

sudo systemctl reload apache2

echo
echo "======================================"
echo " Apache VirtualHost setup completed"
echo "======================================"

sudo systemctl is-active apache2
