FROM debian:12

RUN apt-get update && \
    apt-get install -y \
        php8.2-cli \
        php-mysql \
        wget && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/www/adminer

RUN wget -O /var/www/adminer/index.php \
    https://www.adminer.org/latest.php

COPY tools/setup.sh /setup.sh

RUN chmod +x /setup.sh

EXPOSE 8080

ENTRYPOINT ["/setup.sh"]