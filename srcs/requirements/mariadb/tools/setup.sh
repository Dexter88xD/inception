#!/bin/bash
set -e

DB_PASSWORD="$(cat "${DB_PASSWORD_FILE}")"
MARIADB_ROOT_PASSWORD="$(cat "${MARIADB_ROOT_PASSWORD_FILE}")"

# Initialise MariaDB data directory if empty
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB system tables..."
    mariadb-install-db \
        --user=mysql \
        --datadir=/var/lib/mysql
fi

# Start temporary server only for configuration
echo "Starting temporary MariaDB..."
mariadbd \
    --user=mysql \
    --skip-networking &
pid="$!"

until mariadb-admin ping --silent >/dev/null 2>&1; do
    sleep 1
done

# Create application database only if it doesn't exist
if [ ! -d "/var/lib/mysql/${DB_NAME}" ]; then
    echo "Creating database and user..."
mariadb <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;

CREATE USER IF NOT EXISTS '${DB_USER}'@'%'
IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.*
TO '${DB_USER}'@'%';

ALTER USER 'root'@'localhost'
IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';

FLUSH PRIVILEGES;
EOF
else
    echo "Database ${DB_NAME} already exists. Skipping setup."
fi

echo "Stopping temporary MariaDB..."
mariadb-admin \
    -u root \
    -p"${MARIADB_ROOT_PASSWORD}" \
    shutdown

wait "$pid"

# Start server
echo "Starting MariaDB..."

exec su mysql -s /bin/bash -c "mariadbd"