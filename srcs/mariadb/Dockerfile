FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y mariadb-server && \
    rm -rf /var/lib/apt/lists/*

COPY 50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY setup.sh /setup.sh

RUN chmod +x /setup.sh && \
    mkdir -p /run/mysqld && \
    chown mysql:mysql /run/mysqld

EXPOSE 3306

ENTRYPOINT ["/setup.sh"]
