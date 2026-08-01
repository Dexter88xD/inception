#!/bin/bash

set -e

DB_PASSWORD="$(cat "${DB_PASSWORD_FILE}")"
WP_ADMIN_PASSWORD="$(cat "${WP_ADMIN_PASSWORD_FILE}")"
WP_USER_PASSWORD="$(cat "${WP_USER_PASSWORD_FILE}")"

if [ ! -x /usr/local/bin/wp ]; then
    wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp
    chmod +x /usr/local/bin/wp
fi

if [ ! -f "/var/www/html/wp-config.php" ]; then

    echo "Installing WordPress..."

    mkdir -p /var/www/html

    cd /var/www

    wget -q https://wordpress.org/latest.tar.gz

    tar -xzf latest.tar.gz

    cp -r wordpress/. /var/www/html/

    rm -rf wordpress latest.tar.gz

    cp /var/www/html/wp-config-sample.php \
       /var/www/html/wp-config.php


    echo "Configuring WordPress database..."

    sed -i "s/database_name_here/${DB_NAME}/" \
        /var/www/html/wp-config.php

    sed -i "s/username_here/${DB_USER}/" \
        /var/www/html/wp-config.php

    sed -i "s/password_here/${DB_PASSWORD}/" \
        /var/www/html/wp-config.php

    sed -i "s/localhost/${DB_HOST}/" \
        /var/www/html/wp-config.php

fi

if ! wp core is-installed --path=/var/www/html --allow-root >/dev/null 2>&1; then
    echo "Installing WordPress site..."
    wp core install \
        --path=/var/www/html \
        --allow-root \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_SITE_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"

    echo "Creating additional WordPress user..."
    wp user create \
        --path=/var/www/html \
        --allow-root \
        "${WP_USER_LOGIN}" \
        "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=subscriber
fi

echo "Configuring Redis cache..."

wp config set WP_CACHE true \
    --path=/var/www/html \
    --allow-root \
    --raw \
    --type=constant

wp config set WP_REDIS_HOST "'redis'" \
    --path=/var/www/html \
    --allow-root \
    --raw \
    --type=constant

wp config set WP_REDIS_PORT 6379 \
    --path=/var/www/html \
    --allow-root \
    --raw \
    --type=constant

wp config set WP_REDIS_GRACEFUL true \
    --path=/var/www/html \
    --allow-root \
    --raw \
    --type=constant

if ! wp plugin is-installed redis-cache --path=/var/www/html --allow-root >/dev/null 2>&1; then
    wp plugin install redis-cache \
        --path=/var/www/html \
        --allow-root \
        --activate
else
    wp plugin activate redis-cache \
        --path=/var/www/html \
        --allow-root
fi

wp redis enable \
    --path=/var/www/html \
    --allow-root


echo "Setting permissions..."

chown -R www-data:www-data /var/www/html

find /var/www/html -type d -exec chmod 775 {} \;
find /var/www/html -type f -exec chmod 664 {} \;


echo "Starting PHP-FPM..."

exec "$@"