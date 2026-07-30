FROM debian:12

RUN apt update && \
    apt install -y redis-server && \
    rm -rf /var/lib/apt/lists/*

COPY conf/redit.conf /etc/redis/redis.conf

EXPOSE 6379

CMD ["redis-server", "/etc/redis/redis.conf"]