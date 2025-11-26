#!/bin/bash
set -e

echo "Setting up MariaDB..."

# Create necessary directories
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Initialize the database if not already done
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB database..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
fi

# Process template file with environment variables
envsubst < /etc/mysql/template.sql > /etc/mysql/init.sql

echo "Starting MariaDB..."
exec "$@"