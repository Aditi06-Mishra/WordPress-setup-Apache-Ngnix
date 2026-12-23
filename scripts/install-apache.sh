#!/bin/bash

echo "======================================"
echo " WordPress Apache Installation"
echo "======================================"

echo "[1/6] Updating system..."
sudo apt update
sudo apt upgrade -y

echo "[2/6] Installing Apache..."
sudo apt install -y apache2

echo "[3/6] Installing PHP and PHP-FPM..."
sudo apt install -y \
    php \
    php-fpm \
    php-mysql \
    php-curl \
    php-gd \
    php-mbstring \
    php-xml \
    php-zip \
    php-intl \
    php-imagick \
    php-cli

echo "[4/6] Detecting PHP version..."

PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
PHP_FPM_SERVICE="php${PHP_VERSION}-fpm"
PHP_FPM_SOCKET="/run/php/php${PHP_VERSION}-fpm.sock"

echo "PHP version: ${PHP_VERSION}"
echo "PHP-FPM service: ${PHP_FPM_SERVICE}"
echo "PHP-FPM socket: ${PHP_FPM_SOCKET}"

echo "[5/6] Enabling Apache modules..."

sudo a2enmod proxy
sudo a2enmod proxy_fcgi
sudo a2enmod setenvif
sudo a2enmod rewrite
sudo a2enmod headers

echo "[6/6] Starting services..."

sudo systemctl enable --now apache2
sudo systemctl enable --now "${PHP_FPM_SERVICE}"

echo
echo "======================================"
echo " Installation completed successfully"
echo "======================================"
echo "Apache status:"
sudo systemctl is-active apache2

echo
echo "PHP-FPM status:"
sudo systemctl is-active "${PHP_FPM_SERVICE}"

echo
echo "PHP-FPM socket:"
ls -l "${PHP_FPM_SOCKET}"
