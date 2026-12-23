# WordPress Setup on AWS EC2 using Apache and Nginx

A reproducible step-by-step guide for installing and configuring WordPress on an Ubuntu AWS EC2 instance using:

- Apache HTTP Server
- Nginx
- PHP
- PHP-FPM
- MariaDB
- WordPress
- Apache VirtualHost
- Nginx server configuration
- Bash automation scripts

The setup runs **Apache on port 80** and **Nginx on port 8080** so both web servers can run on the same EC2 instance without a port conflict.

---

# 1. Target Architecture

```text
                         Internet
                            |
                            |
                     AWS EC2 Ubuntu
                            |
              +-------------+-------------+
              |                           |
          Apache :80                 Nginx :8080
              |                           |
              +-------------+-------------+
                            |
                         PHP-FPM
                            |
                         WordPress
                            |
                         MariaDB
```

## Ports Used

| Service | Port | Purpose |
|---|---:|---|
| SSH | 22 | Connect to EC2 |
| Apache | 80 | WordPress website |
| Nginx | 8080 | Nginx WordPress testing |

Apache and Nginx cannot both listen on port 80 at the same time.

Therefore:

```text
Apache → 80
Nginx  → 8080
```

---

# 2. AWS Prerequisites

You need:

- AWS account
- Ubuntu EC2 instance
- EC2 key pair if using SSH
- Security Group
- Internet access from the EC2 instance

The Security Group should allow:

```text
SSH          TCP 22
HTTP         TCP 80
Custom TCP   TCP 8080
```

For learning/testing, port 8080 can be opened temporarily.

For production, restrict unnecessary public ports.

---

# 3. Connect to the EC2 Instance

From your local computer:

```bash
ssh -i your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

Example:

```bash
ssh -i myserver.pem ubuntu@54.123.45.67
```

After connecting:

```text
ubuntu@ip-172-31-xx-xx:~$
```

You are now working inside the AWS EC2 server.

---

# 4. Update Ubuntu

Run:

```bash
sudo apt update
sudo apt upgrade -y
```

Check the operating system:

```bash
cat /etc/os-release
```

Check CPU:

```bash
nproc
```

Check memory:

```bash
free -h
```

Check disk:

```bash
df -h
```

---

# 5. Install Git

Git is required to download the project scripts.

Run:

```bash
sudo apt install -y git
```

Check Git:

```bash
git --version
```

---

# 6. Download the Project

Clone the project:

```bash
git clone https://github.com/Aditi06-Mishra/WordPress-setup-Apache-Ngnix.git
```

Move into the project:

```bash
cd WordPress-setup-Apache-Ngnix
```

Check the project:

```bash
ls
```

Expected:

```text
apache
nginx
scripts
README.md
```

---

# 7. Go to the Scripts Directory

Run:

```bash
cd scripts
```

Check the scripts:

```bash
ls -l
```

The project contains scripts for:

```text
configure-apache-vhost.sh
configure-apache-wordpress.sh
configure-wordpress.sh
install-apache.sh
install-wordpress.sh
setup-apache-wordpress.sh
setup-wordpress-database.sh
```

---

# 8. Give Execute Permission

Run:

```bash
chmod +x *.sh
```

Check:

```bash
ls -l
```

The scripts should have executable permission similar to:

```text
-rwxrwxr-x
```

---

# 9. Install Apache + PHP + PHP-FPM + WordPress + MariaDB

The main Apache setup is automated.

You do **not** need to run every Apache/WordPress script manually.

Run:

```bash
sudo ./setup-apache-wordpress.sh
```

The master script performs the setup in the required order.

Conceptually:

```text
Install Apache
      |
      v
Install PHP + PHP-FPM
      |
      v
Install WordPress
      |
      v
Setup MariaDB
      |
      v
Create WordPress Database
      |
      v
Configure WordPress
      |
      v
Configure Apache VirtualHost
      |
      v
Start/Reload Services
```

Wait until the script finishes.

---

# 10. What the Individual Scripts Do

The project contains several scripts.

## install-apache.sh

Installs:
bash install-apache.sh

```text
Apache
PHP
PHP-FPM
PHP extensions
```

It also enables the Apache modules required for PHP-FPM and WordPress.

---

## install-wordpress.sh

bash install-wordpress.sh

Downloads WordPress from WordPress.org.

The WordPress files are installed under:

```text
/var/www/wordpress
```

The script also configures ownership and basic file permissions.

---

## setup-wordpress-database.sh

Installs and configures MariaDB.

The WordPress database is:

```text
Database: wordpress
User:     wordpress
```

The database is used by the WordPress installation.

---

## configure-wordpress.sh

Creates:

```text
/var/www/wordpress/wp-config.php
```

The file contains the WordPress database connection configuration.

---

## configure-apache-vhost.sh

Creates the Apache VirtualHost configuration.

Apache listens on:

```text
80
```

The WordPress document root is:

```text
/var/www/wordpress
```

The current configuration uses:

```text
ServerName localhost
```

This is intentional for the initial setup.

When you have a real domain, the Apache VirtualHost can be changed to your actual domain.

---

# 11. Verify Apache

Check Apache:

```bash
sudo systemctl status apache2 --no-pager
```

Or:

```bash
sudo systemctl is-active apache2
```

Expected:

```text
active
```

Check Apache version:

```bash
apache2 -v
```

---

# 12. Verify PHP

Check PHP:

```bash
php -v
```

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

You should see a PHP-FPM service similar to:

```text
php8.x-fpm.service
```

The exact PHP version depends on the Ubuntu version and installed packages.

---

# 13. Verify MariaDB

Check MariaDB:

```bash
sudo systemctl status mariadb --no-pager
```

Expected:

```text
active (running)
```

Check the databases:

```bash
sudo mysql -e "SHOW DATABASES;"
```

You should see:

```text
wordpress
```

---

# 14. Verify WordPress Files

Check the WordPress directory:

```bash
sudo ls -la /var/www/wordpress
```

You should see files such as:

```text
wp-admin
wp-content
wp-includes
wp-config.php
index.php
```

Check ownership:

```bash
sudo ls -ld /var/www/wordpress
```

The web server should own the WordPress files:

```text
www-data www-data
```

---

# 15. Verify Apache Port 80

Check port 80:

```bash
sudo ss -lntp | grep :80
```

You should see Apache listening on port 80.

Test locally:

```bash
curl -I http://localhost
```

---

# 16. Open WordPress in the Browser

Find your EC2 Public IPv4 address in AWS.

Then open:

```text
http://YOUR_EC2_PUBLIC_IP
```

Example:

```text
http://54.123.45.67
```

If everything is working, the WordPress page should load.

---

# 17. Complete WordPress Installation

When the WordPress setup page opens in the browser, WordPress will ask for the site configuration.

Complete the WordPress setup from the browser.

The database configuration has already been prepared by the setup scripts.

---

# 18. Apache VirtualHost Configuration

The Apache configuration is created under:

```text
/etc/apache2/sites-available/
```

Check it:

```bash
ls -l /etc/apache2/sites-available/
```

The WordPress configuration should be:

```text
wordpress.conf
```

Check enabled sites:

```bash
ls -l /etc/apache2/sites-enabled/
```

Apache uses the following structure:

```text
sites-available/
        |
        | configuration
        v
wordpress.conf
        |
        | enabled
        v
sites-enabled/
        |
        v
wordpress.conf -> ../sites-available/wordpress.conf
```

---

# 19. Verify Apache VirtualHost

Run:

```bash
sudo apache2ctl -S
```

This shows:

- Virtual hosts
- Listening addresses
- Ports
- Server names
- Configuration files
- Default virtual host

Also test the Apache configuration:

```bash
sudo apache2ctl configtest
```

Expected:

```text
Syntax OK
```

If the configuration is valid:

```bash
sudo systemctl reload apache2
```

---

# 20. Install Nginx

Apache is already using port 80.

Therefore Nginx will use port 8080.

Install Nginx:

```bash
sudo apt update
sudo apt install -y nginx
```

Check Nginx:

```bash
nginx -v
```

---

# 21. Stop the Default Nginx Site

The default Nginx site may use port 80.

Since Apache is already using port 80, disable the default Nginx site:

```bash
sudo rm -f /etc/nginx/sites-enabled/default
```

Do not start Nginx yet if the configuration has not been changed to port 8080.

---

# 22. Configure Nginx for Port 8080

The repository contains the Nginx configuration:

```text
nginx/wordpress.conf
```

First return to the project root:

```bash
cd ~/WordPress-setup-Apache-Ngnix
```

Check the Nginx configuration file:

```bash
cat nginx/wordpress.conf.example
```

Copy the repository configuration into Nginx:

```bash
sudo cp nginx/wordpress.conf.example /etc/nginx/sites-available/wordpress.conf
```

Create the enabled-site symlink:

```bash
sudo ln -sf /etc/nginx/sites-available/wordpress.conf /etc/nginx/sites-enabled/wordpress.conf
```

---

# 23. Test Nginx Configuration

Run:

```bash
sudo nginx -t
```

Expected:

```text
syntax is ok
test is successful
```

Do not continue if the test fails.

Check the error shown by:

```bash
sudo nginx -t
```

---

# 24. Start Nginx

After the configuration test succeeds:

```bash
sudo systemctl enable --now nginx
```

Check Nginx:

```bash
sudo systemctl status nginx --no-pager
```

Expected:

```text
active (running)
```

---

# 25. Verify Nginx Port 8080

Run:

```bash
sudo ss -lntp | grep :8080
```

Nginx should be listening on:

```text
8080
```

Test from inside EC2:

```bash
curl http://localhost:8080
```

---

# 26. Test Nginx From Your Browser

Make sure the EC2 Security Group allows:

```text
Custom TCP
Port: 8080
Source: 0.0.0.0/0
```

For testing, open:

```text
http://YOUR_EC2_PUBLIC_IP:8080
```

Example:

```text
http://54.123.45.67:8080
```

You can now test both web servers:

```text
Apache
http://YOUR_EC2_PUBLIC_IP

Nginx
http://YOUR_EC2_PUBLIC_IP:8080
```

---

# 27. Verify Both Web Servers

Check Apache:

```bash
sudo systemctl is-active apache2
```

Check Nginx:

```bash
sudo systemctl is-active nginx
```

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

Check MariaDB:

```bash
sudo systemctl is-active mariadb
```

Check all listening ports:

```bash
sudo ss -lntp
```

The important ports should include:

```text
:80
:8080
```

Conceptually:

```text
EC2
 |
 +---- Apache  :80
 |
 +---- Nginx   :8080
 |
 +---- PHP-FPM
 |
 +---- MariaDB
```

---

# 28. Check Which Process Uses a Port

Apache:

```bash
sudo ss -lntp | grep :80
```

Nginx:

```bash
sudo ss -lntp | grep :8080
```

This is useful when troubleshooting port conflicts.

---

# 29. Check Apache Logs

Apache logs are stored under:

```text
/var/log/apache2/
```

List them:

```bash
sudo ls -lh /var/log/apache2/
```

Main error log:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

Follow the log live:

```bash
sudo tail -f /var/log/apache2/error.log
```

---

# 30. Check Nginx Logs

Nginx logs are stored under:

```text
/var/log/nginx/
```

List them:

```bash
sudo ls -lh /var/log/nginx/
```

Check the error log:

```bash
sudo tail -n 50 /var/log/nginx/error.log
```

Follow the log:

```bash
sudo tail -f /var/log/nginx/error.log
```

---

# 31. Useful Apache Commands

Check configuration:

```bash
sudo apache2ctl configtest
```

Show virtual hosts:

```bash
sudo apache2ctl -S
```

Show Apache modules:

```bash
apache2ctl -M
```

Show Apache version:

```bash
apache2 -v
```

Check status:

```bash
sudo systemctl status apache2
```

Reload:

```bash
sudo systemctl reload apache2
```

Restart:

```bash
sudo systemctl restart apache2
```

---

# 32. Useful Nginx Commands

Check configuration:

```bash
sudo nginx -t
```

Show Nginx version:

```bash
nginx -v
```

Check status:

```bash
sudo systemctl status nginx
```

Reload:

```bash
sudo systemctl reload nginx
```

Restart:

```bash
sudo systemctl restart nginx
```

---

# 33. Useful WordPress Commands

Check WordPress files:

```bash
sudo ls -la /var/www/wordpress
```

Check WordPress configuration:

```bash
sudo ls -l /var/www/wordpress/wp-config.php
```

Check WordPress ownership:

```bash
sudo ls -ld /var/www/wordpress
```

Check database:

```bash
sudo mysql -e "SHOW DATABASES;"
```

---

# 34. Troubleshooting

## Apache does not start

Run:

```bash
sudo apache2ctl configtest
```

Then:

```bash
sudo systemctl status apache2 --no-pager
```

Check the log:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

---

## Nginx does not start

Run:

```bash
sudo nginx -t
```

Then:

```bash
sudo systemctl status nginx --no-pager
```

Check:

```bash
sudo tail -n 50 /var/log/nginx/error.log
```

---

## Port 80 is already in use

Run:

```bash
sudo ss -lntp | grep :80
```

Apache should use port 80.

Nginx should **not** use port 80 in this setup.

Nginx should use:

```text
8080
```

---

## Port 8080 does not open

Check Nginx:

```bash
sudo systemctl status nginx --no-pager
```

Check the port:

```bash
sudo ss -lntp | grep :8080
```

Check AWS Security Group and make sure TCP 8080 is allowed.

---

## WordPress does not open

Check Apache:

```bash
sudo systemctl is-active apache2
```

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

Check MariaDB:

```bash
sudo systemctl is-active mariadb
```

Check WordPress:

```bash
sudo ls -la /var/www/wordpress
```

Check Apache logs:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

---

## PHP is not working

Check:

```bash
php -v
```

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

Check the PHP-FPM socket:

```bash
ls -l /run/php/
```

---

# 35. Project Structure

```text
WordPress-setup-Apache-Ngnix/
│
├── apache/
│   └── wordpress.conf
│
├── nginx/
│   └── wordpress.conf
│
├── scripts/
│   ├── configure-apache-vhost.sh
│   ├── configure-apache-wordpress.sh
│   ├── configure-wordpress.sh
│   ├── install-apache.sh
│   ├── install-wordpress.sh
│   ├── setup-apache-wordpress.sh
│   └── setup-wordpress-database.sh
│
└── README.md
```

---

# 36. Complete Quick Setup

If you already have an Ubuntu EC2 instance and are connected to it, the basic setup is:

```bash
sudo apt update
sudo apt upgrade -y

sudo apt install -y git

git clone https://github.com/Aditi06-Mishra/WordPress-setup-Apache-Ngnix.git

cd WordPress-setup-Apache-Ngnix/scripts

chmod +x *.sh

sudo ./setup-apache-wordpress.sh
```

After Apache + WordPress finishes, install/configure Nginx:

```bash
sudo apt install -y nginx

sudo rm -f /etc/nginx/sites-enabled/default

cd ~/WordPress-setup-Apache-Ngnix

sudo cp nginx/wordpress.conf /etc/nginx/sites-available/wordpress.conf

sudo ln -sf /etc/nginx/sites-available/wordpress.conf /etc/nginx/sites-enabled/wordpress.conf

sudo nginx -t

sudo systemctl enable --now nginx
```

Then verify:

```bash
sudo systemctl is-active apache2
sudo systemctl is-active nginx
sudo systemctl is-active mariadb
php -v
sudo ss -lntp | grep -E ':80|:8080'
```

Expected architecture:

```text
Apache   → 80
Nginx    → 8080
MariaDB  → database
PHP-FPM  → PHP processing
WordPress → /var/www/wordpress
```

---

# 37. Domain-Based WordPress Hosting

When you have a real domain, configure DNS so that:

```text
yourdomain.com
      |
      v
EC2 Public IP
      |
      v
Apache :80
      |
      v
WordPress
```

The Apache VirtualHost can then use:

```apache
<VirtualHost *:80>

    ServerName yourdomain.com

    DocumentRoot /var/www/wordpress

    <Directory /var/www/wordpress>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

</VirtualHost>
```

After changing the configuration:

```bash
sudo apache2ctl configtest
```

Expected:

```text
Syntax OK
```

Then:

```bash
sudo systemctl reload apache2
```

---

# 38. HTTPS / Production Considerations

This project is primarily a learning and deployment reference.

Before using this setup for a real production WordPress website, configure:

- Real domain name
- DNS
- HTTPS/TLS
- Secure database credentials
- Secrets management
- AWS Security Group restrictions
- WordPress security hardening
- Regular backups
- Database backups
- Monitoring
- Log management
- OS updates
- WordPress updates
- PHP updates

Do **not** put real production passwords, private keys, API keys, or AWS credentials into GitHub.

The database password currently used by the learning scripts is an example password and must be changed before production use.

For production, consider:

```text
Internet
   |
   v
HTTPS :443
   |
   v
Apache / Nginx
   |
   v
PHP-FPM
   |
   v
WordPress
   |
   v
Amazon RDS / MariaDB
```

---

# 39. Final Verification

Run:

```bash
sudo systemctl is-active apache2
sudo systemctl is-active nginx
sudo systemctl is-active mariadb
```

Check PHP:

```bash
php -v
```

Check WordPress:

```bash
sudo ls -la /var/www/wordpress
```

Check Apache:

```bash
sudo apache2ctl configtest
```

Check Nginx:

```bash
sudo nginx -t
```

Check ports:

```bash
sudo ss -lntp | grep -E ':80|:8080'
```

Expected:

```text
Apache → :80
Nginx  → :8080
```

Browser testing:

```text
WordPress through Apache:
http://YOUR_EC2_PUBLIC_IP

WordPress through Nginx:
http://YOUR_EC2_PUBLIC_IP:8080
```

The two URLs allow you to verify that both web servers are running on the same AWS EC2 instance.

---

# 40. Important Notes

This setup intentionally keeps the architecture simple:

```text
Apache :80
     |
     +---- WordPress
     |
     +---- PHP-FPM
     |
     +---- MariaDB


Nginx :8080
     |
     +---- WordPress
     |
     +---- PHP-FPM
```

Apache and Nginx are **not configured to listen on the same port**.

Apache uses:

```text
80
```

Nginx uses:

```text
8080
```

This makes it possible to test both web servers independently on one EC2 instance.
