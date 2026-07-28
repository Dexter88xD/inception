FROM debian:12

RUN apt-get update && \
    apt-get install -y \
        php-fpm \
        php-mysql \
        wget && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/www/adminer

RUN wget -O /var/www/adminer/index.php \
    https://www.adminer.org/adminer-5.5.1.php

RUN sed -i \
    's|^listen = .*|listen = 9000|' \
    /etc/php/*/fpm/pool.d/www.conf

COPY tools/setup.sh /setup.sh

RUN chmod +x /setup.sh

ENTRYPOINT ["/setup.sh"]