# WordPress Setup on AWS EC2 — Apache & Nginx

A practical guide for deploying WordPress on an AWS EC2 Ubuntu server using Apache, Nginx, PHP-FPM, and MariaDB.

## Architecture

```text
                    Internet
                       |
                       |
                  AWS EC2
                       |
          +------------+------------+
          |                         |
       Apache                    Nginx
       Port 80                  Port 8080
          |                         |
          +------------+------------+
                       |
                    PHP-FPM
                       |
                    WordPress
                       |
                    MariaDB
```

## Technologies Used

- AWS EC2
- Ubuntu Linux
- Apache2
- Nginx
- PHP
- PHP-FPM
- MariaDB
- WordPress
- Bash Shell Scripts
- Git & GitHub

## Project Structure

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
│   ├── install-apache.sh
│   ├── install-wordpress.sh
│   ├── setup-wordpress-database.sh
│   ├── configure-wordpress.sh
│   ├── configure-apache-vhost.sh
│   ├── configure-apache-wordpress.sh
│   └── setup-apache-wordpress.sh
│
└── README.md
```

## Prerequisites

Before starting, make sure you have:

- An AWS account
- An Ubuntu EC2 instance
- SSH access to the EC2 instance
- A security group allowing the required ports
- Git installed on the server

For Apache:

```text
TCP 80
```

For Nginx testing:

```text
TCP 8080
```

SSH:

```text
TCP 22
```

## Step 1 — Connect to the EC2 Server

Connect to your Ubuntu EC2 instance using SSH.

Example:

```bash
ssh -i your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

## Step 2 — Update the System

```bash
sudo apt update
sudo apt upgrade -y
```

Check the operating system:

```bash
cat /etc/os-release
```

## Step 3 — Clone the Repository

Clone the GitHub repository:

```bash
git clone https://github.com/Aditi06-Mishra/WordPress-setup-Apache-Ngnix.git
```

Move into the scripts directory:

```bash
cd WordPress-setup-Apache-Ngnix/scripts
```

Check the available scripts:

```bash
ls -l
```

## Step 4 — Make Scripts Executable

```bash
chmod +x *.sh
```

Verify:

```bash
ls -l
```

The shell scripts should have executable permissions.

## Step 5 — Run the Complete WordPress + Apache Setup

The master script performs the setup in the correct order:

```bash
sudo ./setup-apache-wordpress.sh
```

The master script performs:

```text
1. Install Apache and PHP
2. Install WordPress
3. Configure MariaDB
4. Configure WordPress
5. Configure Apache VirtualHost
```

## Individual Scripts

### Apache and PHP Installation

```bash
sudo ./install-apache.sh
```

This installs:

- Apache2
- PHP
- PHP-FPM
- PHP extensions required by WordPress

It also enables the required Apache modules.

### WordPress Installation

```bash
sudo ./install-wordpress.sh
```

This:

1. Downloads WordPress
2. Extracts the WordPress files
3. Installs them under:

```text
/var/www/wordpress
```

4. Sets the required ownership and permissions.

### MariaDB Database Setup

```bash
sudo ./setup-wordpress-database.sh
```

This creates:

```text
Database: wordpress
User:     wordpress
```

The database password configured in the script must match the password used by the WordPress configuration.

> **Security:** Do not use a real production password in a public GitHub repository. For production deployments, use a secure secret-management method.

### WordPress Configuration

```bash
sudo ./configure-wordpress.sh
```

This creates:

```text
/var/www/wordpress/wp-config.php
```

and configures the WordPress database connection.

### Apache VirtualHost Configuration

```bash
sudo ./configure-apache-vhost.sh
```

This creates the Apache VirtualHost configuration and configures PHP-FPM through Apache.

Apache listens on:

```text
Port 80
```

The current configuration uses:

```text
ServerName localhost
```

Replace this with your actual domain when the domain is ready.

## Step 6 — Verify Apache

Check Apache:

```bash
sudo systemctl status apache2
```

Or:

```bash
sudo systemctl is-active apache2
```

Test the Apache configuration:

```bash
sudo apache2ctl configtest
```

Expected result:

```text
Syntax OK
```

## Step 7 — Verify PHP-FPM

Check the PHP version:

```bash
php -v
```

Check PHP-FPM:

```bash
systemctl list-units --type=service | grep php
```

## Step 8 — Verify MariaDB

```bash
sudo systemctl status mariadb
```

Check the WordPress database:

```bash
sudo mysql -e "SHOW DATABASES;"
```

You should see:

```text
wordpress
```

## Step 9 — Test WordPress

Find the EC2 public IP address:

```bash
curl ifconfig.me
```

Then open:

```text
http://YOUR_EC2_PUBLIC_IP
```

If the Apache configuration is correct, the WordPress site should be reachable.

## Nginx Setup

Nginx configuration is maintained separately in:

```text
nginx/
```

Nginx is intended for testing on:

```text
Port 8080
```

This keeps Apache on port 80 for the primary WordPress site.

Check the Nginx configuration before starting the service:

```bash
sudo nginx -t
```

Start Nginx:

```bash
sudo systemctl enable --now nginx
```

Check the service:

```bash
sudo systemctl status nginx
```

Test:

```bash
curl http://localhost:8080
```

## Apache vs Nginx

| Component | Apache | Nginx |
|---|---|---|
| Web server | Apache2 | Nginx |
| Port | 80 | 8080 |
| PHP | PHP-FPM | PHP-FPM |
| WordPress | Yes | Yes |
| Configuration | VirtualHost | Server Block |

## Useful Linux Commands

Check listening ports:

```bash
sudo ss -lntp
```

Check Apache:

```bash
sudo systemctl status apache2
```

Check Nginx:

```bash
sudo systemctl status nginx
```

Check MariaDB:

```bash
sudo systemctl status mariadb
```

Check PHP:

```bash
php -v
```

Check Apache configuration:

```bash
sudo apache2ctl configtest
```

Check Nginx configuration:

```bash
sudo nginx -t
```

## Troubleshooting

### Apache is not starting

```bash
sudo apache2ctl configtest
sudo journalctl -u apache2 --no-pager -n 50
```

### Nginx is not starting

```bash
sudo nginx -t
sudo journalctl -u nginx --no-pager -n 50
```

### Check Apache logs

```bash
sudo tail -f /var/log/apache2/wordpress_error.log
```

```bash
sudo tail -f /var/log/apache2/wordpress_access.log
```

### Check PHP-FPM

```bash
systemctl list-units --type=service | grep php
```

### Check WordPress files

```bash
sudo ls -la /var/www/wordpress
```

## Security Notes

For a production deployment:

- Do not commit real passwords to GitHub.
- Use AWS Secrets Manager, Systems Manager Parameter Store, or another secret-management solution.
- Configure HTTPS with a valid TLS certificate.
- Restrict the EC2 security group to only the required ports.
- Keep Ubuntu, Apache, Nginx, PHP, MariaDB, and WordPress updated.
- Disable unnecessary services and modules.
- Use strong database credentials.
- Configure appropriate WordPress file permissions.
- Regularly back up the WordPress database and files.

## Project Status

### Completed

- [x] AWS EC2 Ubuntu environment
- [x] Apache installation script
- [x] PHP/PHP-FPM installation
- [x] WordPress installation script
- [x] MariaDB database setup script
- [x] WordPress configuration script
- [x] Apache VirtualHost script
- [x] Master Apache + WordPress setup script
- [x] Nginx configuration directory

### To Be Completed

- [ ] Configure actual production domain
- [ ] Configure HTTPS/TLS
- [ ] Complete Nginx testing on port 8080
- [ ] Production secret management
- [ ] Production backup strategy

## Author

**Aditi Mishra**
