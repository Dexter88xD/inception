#!/bin/bash

set -e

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


echo "Setting permissions..."

chown -R www-data:www-data /var/www/html


echo "Starting PHP-FPM..."

exec "$@"
