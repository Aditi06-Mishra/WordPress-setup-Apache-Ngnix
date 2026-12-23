# WordPress Setup on AWS EC2 using Apache & Nginx

This project provides a simple, automated way to install and configure **WordPress on an Ubuntu AWS EC2 server** using:

- Apache
- Nginx
- PHP
- PHP-FPM
- MariaDB
- WordPress
- Bash Shell Scripts

The goal is to make the setup easy for someone doing this for the **first time**.

---

# 1. Architecture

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

### Ports used

| Service | Port |
|---|---:|
| SSH | 22 |
| Apache | 80 |
| Nginx | 8080 |

Apache is used for the main WordPress website on **port 80**.

Nginx is configured separately on **port 8080** for testing and comparison.

---

# 2. What You Need Before Starting

You need:

1. An AWS account
2. An Ubuntu EC2 instance
3. A key pair (`.pem`) for SSH
4. A Security Group allowing:
   - SSH — `22`
   - HTTP — `80`
   - Custom TCP — `8080`
5. The EC2 instance should have internet access.

---

# 3. Connect to Your EC2 Server

From your local computer, connect to your Ubuntu EC2 instance:

```bash
ssh -i your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

Example:

```bash
ssh -i myserver.pem ubuntu@54.123.45.67
```

After successful login, you should see something similar to:

```text
ubuntu@ip-172-31-xx-xx:~$
```

---

# 4. Update Ubuntu

Copy and paste:

```bash
sudo apt update
sudo apt upgrade -y
```

Check the operating system:

```bash
cat /etc/os-release
```

---

# 5. Install Git

Copy and paste:

```bash
sudo apt install -y git
```

Check Git:

```bash
git --version
```

---

# 6. Download This Project

Clone the GitHub repository:

```bash
git clone https://github.com/Aditi06-Mishra/WordPress-setup-Apache-Ngnix.git
```

Move into the project:

```bash
cd WordPress-setup-Apache-Ngnix
```

Check the project files:

```bash
ls
```

You should see:

```text
apache
nginx
scripts
README.md
```

---

# 7. Go to the Scripts Directory

```bash
cd scripts
```

Check the scripts:

```bash
ls -l
```

You should see:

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

# 8. Give Permission to the Scripts

Run:

```bash
chmod +x *.sh
```

Check:

```bash
ls -l
```

The scripts should now have executable permission.

For example:

```text
-rwxrwxr-x
```

---

# 9. Install WordPress + Apache Automatically

You do **not** need to run every script manually.

Run only the master script:

```bash
sudo ./setup-apache-wordpress.sh
```

This script automatically runs the required setup in the correct order.

### It performs:

```text
1. Install Apache
       ↓
2. Install PHP + PHP-FPM
       ↓
3. Install WordPress
       ↓
4. Install MariaDB
       ↓
5. Create WordPress database
       ↓
6. Configure WordPress
       ↓
7. Configure Apache VirtualHost
       ↓
8. Start/Reload required services
```

Wait until the script finishes.

---

# 10. What the Individual Scripts Do

The master script uses the following scripts.

## install-apache.sh

Installs:

```text
Apache
PHP
PHP-FPM
PHP extensions
```

It also enables the required Apache modules.

---

## install-wordpress.sh

Downloads WordPress from WordPress.org and installs it in:

```text
/var/www/wordpress
```

It also sets the required ownership and permissions.

---

## setup-wordpress-database.sh

Installs MariaDB and creates:

```text
Database:
wordpress

User:
wordpress
```

The database credentials are used by WordPress.

> For a real production deployment, never store a real database password directly in a public GitHub repository. Use a secret-management solution.

---

## configure-wordpress.sh

Creates:

```text
/var/www/wordpress/wp-config.php
```

and configures the WordPress database connection.

---

## configure-apache-vhost.sh

Creates the Apache VirtualHost configuration.

Apache listens on:

```text
80
```

The current configuration uses:

```text
ServerName localhost
```

When you have your actual domain, replace `localhost` with your domain.

---

# 11. Verify Apache

Check Apache:

```bash
sudo systemctl status apache2 --no-pager
```

You can also use:

```bash
sudo systemctl is-active apache2
```

Expected:

```text
active
```

---

# 12. Verify PHP

Run:

```bash
php -v
```

You should see the installed PHP version.

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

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

Check the WordPress database:

```bash
sudo mysql -e "SHOW DATABASES;"
```

You should see:

```text
wordpress
```

---

# 14. Verify Apache Port 80

Run:

```bash
sudo ss -lntp | grep :80
```

You should see Apache listening on port `80`.

You can also check:

```bash
curl -I http://localhost
```

---

# 15. Open WordPress

Find your EC2 public IP.

From AWS, copy the **Public IPv4 address** of your EC2 instance.

Then open in your browser:

```text
http://YOUR_EC2_PUBLIC_IP
```

Example:

```text
http://54.123.45.67
```

You should see the WordPress setup page.

---

# 16. Nginx Setup

Nginx is configured separately because Apache is already using port `80`.

For this project:

```text
Apache → 80
Nginx  → 8080
```

This allows both web servers to exist on the same EC2 instance without a port conflict.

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

# 17. Configure Nginx

The Nginx configuration is located in:

```text
nginx/
```

Copy the configuration into the Nginx sites directory according to the configuration provided in this repository.

Then test the configuration:

```bash
sudo nginx -t
```

Expected:

```text
syntax is ok
test is successful
```

---

# 18. Start Nginx

```bash
sudo systemctl enable --now nginx
```

Check:

```bash
sudo systemctl status nginx --no-pager
```

---

# 19. Configure Nginx on Port 8080

Because Apache is using port `80`, Nginx uses:

```text
8080
```

Check the port:

```bash
sudo ss -lntp | grep :8080
```

Test locally:

```bash
curl http://localhost:8080
```

From your computer, open:

```text
http://YOUR_EC2_PUBLIC_IP:8080
```

Make sure your AWS Security Group allows:

```text
Custom TCP
Port: 8080
Source: 0.0.0.0/0
```

For production, restrict the source where appropriate instead of opening it publicly.

---

# 20. Useful Verification Commands

### Check all listening ports

```bash
sudo ss -lntp
```

### Check Apache

```bash
sudo systemctl status apache2
```

### Check Nginx

```bash
sudo systemctl status nginx
```

### Check MariaDB

```bash
sudo systemctl status mariadb
```

### Check PHP

```bash
php -v
```

### Check Apache configuration

```bash
sudo apache2ctl configtest
```

Expected:

```text
Syntax OK
```

### Check Nginx configuration

```bash
sudo nginx -t
```

Expected:

```text
syntax is ok
test is successful
```

---

# 21. Troubleshooting

## Apache is not working

Run:

```bash
sudo apache2ctl configtest
```

Then:

```bash
sudo systemctl status apache2 --no-pager
```

Check the error log:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

---

## Nginx is not working

Run:

```bash
sudo nginx -t
```

Then:

```bash
sudo systemctl status nginx --no-pager
```

Check the log:

```bash
sudo tail -n 50 /var/log/nginx/error.log
```

---

## PHP-FPM problem

Find the PHP-FPM service:

```bash
systemctl list-units --type=service | grep php
```

Check the service:

```bash
sudo systemctl status php*-fpm
```

---

## WordPress files are missing

Check:

```bash
sudo ls -la /var/www/wordpress
```

---

## Check which process is using a port

For Apache:

```bash
sudo ss -lntp | grep :80
```

For Nginx:

```bash
sudo ss -lntp | grep :8080
```

---

# 22. Project Structure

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

# 23. Complete Quick Setup

If you already have an Ubuntu EC2 instance and have connected through SSH, the basic setup is:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y git

git clone https://github.com/Aditi06-Mishra/WordPress-setup-Apache-Ngnix.git

cd WordPress-setup-Apache-Ngnix/scripts

chmod +x *.sh

sudo ./setup-apache-wordpress.sh
```

After the script completes:

```bash
sudo systemctl status apache2 --no-pager
sudo systemctl status mariadb --no-pager
php -v
```

Then open:

```text
http://YOUR_EC2_PUBLIC_IP
```

---

# 24. Production Considerations

This project is designed as a practical deployment and learning guide.

Before using it for a real production website, additionally configure:

- A real domain name
- DNS records
- HTTPS/TLS
- Secure database credentials
- AWS Secrets Manager or Parameter Store
- EC2 security-group restrictions
- WordPress security hardening
- Automatic backups
- Database backups
- Monitoring and logging
- Regular OS and application updates

Do not commit production passwords, private keys, API keys, or other secrets to GitHub.

---

# Author

**Aditi Mishra**
