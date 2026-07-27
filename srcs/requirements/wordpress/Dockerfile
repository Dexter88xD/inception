FROM debian:12

RUN apt-get update && \
    apt-get install -y \
        php8.2-fpm \
        php8.2-cli \
        php8.2-mysql \
        wget \
        tar && \
    rm -rf /var/lib/apt/lists/*

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup.sh /setup.sh

RUN chmod +x /setup.sh

EXPOSE 9000

ENTRYPOINT ["/setup.sh"]

CMD ["php-fpm8.2", "-F"]