#!/bin/bash
set -e

echo "Starting WordPress setup..."
echo "Waiting for MariaDB to be ready..."

# Wait until MariaDB is ready avec les bons paramètres
until mysqladmin ping -h"$DB_HOST" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
  echo "Waiting for database connection..."
  sleep 3
done

echo "MariaDB is ready!"

# Move to the web root
cd /var/www/html

# Check if WP is already installed
if [ ! -f wp-config.php ]; then
    echo "WordPress not found. Installing..."

    # Download WP core files
    wp core download --allow-root
    
    # Create config with custom DB settings
    wp config create --allow-root \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="${DB_HOST}:3306" \
        --dbcharset=utf8mb4

    # Test database connection before proceeding
    echo "Testing database connection..."
    if ! wp db check --allow-root; then
        echo "Database connection failed!"
        exit 1
    fi
    
    # Install WP with custom settings
    wp core install --allow-root \
        --url="${URL}" \
        --title="${TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"
    
    # Create a secondary user with editor role
    wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=editor \
        --allow-root || echo "User already exists"

    echo "WordPress installed and configured successfully!"
    
else
    echo "WordPress already installed. Checking configuration..."
    
    # Vérifier la configuration de la base de données
    if ! wp db check --allow-root 2>/dev/null; then
        echo "Database connection issue detected. Recreating config..."
        rm -f wp-config.php
        
        wp config create --allow-root \
            --dbname="${MYSQL_DATABASE}" \
            --dbuser="${MYSQL_USER}" \
            --dbpass="${MYSQL_PASSWORD}" \
            --dbhost="${DB_HOST}:3306" \
            --dbcharset=utf8mb4
    fi
fi

# Set correct permissions
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

echo "Starting PHP-FPM..."
exec "$@"